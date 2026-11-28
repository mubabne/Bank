import 'dart:convert';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/gmail/v1.dart';

import 'bank_transaction.dart';

const gmailReadonlyScope = 'https://www.googleapis.com/auth/gmail.readonly';

const googleOAuthWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue:
      '1034954657947-rto256igsjd879sd027vac1438u6m211.apps.googleusercontent.com',
);

class GmailSyncResult {
  const GmailSyncResult({
    required this.transactions,
    required this.messagesScanned,
    required this.searchQuery,
    this.currentBalance,
    this.balanceCurrency = 'MNT',
  });

  final List<BankTransaction> transactions;
  final int messagesScanned;
  final String searchQuery;
  final double? currentBalance;
  final String balanceCurrency;

  bool get isFullScan => searchQuery.contains('newer_than:');
}

class GmailService {
  GmailService._();

  static final instance = GmailService._();

  static const scopes = <String>[gmailReadonlyScope];

  final _signIn = GoogleSignIn.instance;
  GmailApi? _gmailApi;
  bool _initialized = false;

  GoogleSignInAccount? account;

  bool get isConnected => account != null && _gmailApi != null;

  Future<GoogleSignInAccount> connect() async {
    if (googleOAuthWebClientId.isEmpty) {
      throw const GmailSetupException(
        'The Google OAuth client ID has not been configured yet.',
      );
    }

    await _ensureInitialized();
    if (!_signIn.supportsAuthenticate()) {
      throw const GmailSetupException(
        'This sign-in flow is currently configured for Android and iOS.',
      );
    }

    final signedInAccount = await _signIn.authenticate(scopeHint: scopes);
    var authorization = await signedInAccount.authorizationClient
        .authorizationForScopes(scopes);
    authorization ??= await signedInAccount.authorizationClient.authorizeScopes(
      scopes,
    );

    _gmailApi = GmailApi(authorization.authClient(scopes: scopes));
    account = signedInAccount;
    return signedInAccount;
  }

  Future<void> disconnect() async {
    final shouldDisconnect = _initialized && account != null;
    _gmailApi = null;
    account = null;
    if (shouldDisconnect) await _signIn.disconnect();
  }

  static const bankSender = 'alert@golomtbank.com';

  static String bankQuery({int? afterSeconds}) => afterSeconds == null
      ? 'from:$bankSender newer_than:90d'
      : 'from:$bankSender after:$afterSeconds';

  Future<GmailSyncResult> syncBankTransactions({String? query}) async {
    query ??= bankQuery();
    final api = _gmailApi;
    if (api == null) {
      throw const GmailSetupException(
        'Connect a Gmail account before syncing.',
      );
    }

    // One search call (Gmail allows up to 500 results per page): searches
    // count against the per-user "Total Query Cost" quota.
    final messageRefs = <Message>[];
    String? pageToken;
    do {
      final response = await _withRateLimitRetry(
        () => api.users.messages.list(
          'me',
          q: query,
          maxResults: _maxMessages,
          pageToken: pageToken,
        ),
      );
      messageRefs.addAll(response.messages ?? const <Message>[]);
      pageToken = response.nextPageToken;
    } while (pageToken != null && messageRefs.length < _maxMessages);
    final parsedMessages = <_ParsedBankMessage>[];

    for (var start = 0; start < messageRefs.length; start += _fetchBatchSize) {
      final end = (start + _fetchBatchSize).clamp(0, messageRefs.length);
      final batch = messageRefs.sublist(start, end);
      final parsedBatch = await Future.wait(
        batch.map((messageRef) async {
          final id = messageRef.id;
          if (id == null) {
            return _ParsedBankMessage(
              observedAt: DateTime.fromMillisecondsSinceEpoch(0),
            );
          }
          final message = await _withRateLimitRetry(
            () => api.users.messages.get('me', id, format: 'full'),
          );
          return _parseMessage(message);
        }),
      );
      parsedMessages.addAll(parsedBatch);
      if (end < messageRefs.length) {
        await Future<void>.delayed(_batchPause);
      }
    }

    final transactions =
        parsedMessages
            .map((parsed) => parsed.transaction)
            .whereType<BankTransaction>()
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final balances =
        parsedMessages.where((parsed) => parsed.balance != null).toList()
          ..sort((a, b) => b.observedAt.compareTo(a.observedAt));
    final latestBalance = balances.isEmpty ? null : balances.first;

    return GmailSyncResult(
      transactions: transactions,
      messagesScanned: messageRefs.length,
      searchQuery: query,
      currentBalance: latestBalance?.balance,
      balanceCurrency: 'MNT',
    );
  }

  static const _maxMessages = 500;
  static const _fetchBatchSize = 5;
  static const _batchPause = Duration(milliseconds: 250);
  static const _maxRetries = 4;

  static bool isRateLimitError(Object error) {
    if (error is! DetailedApiRequestError) return false;
    if (error.status == 429) return true;
    if (error.status != 403) return false;
    final message = error.message?.toLowerCase() ?? '';
    return message.contains('quota') || message.contains('rate limit');
  }

  /// Retries Gmail calls rejected for rate/quota limits with exponential
  /// backoff (2s, 4s, 8s, 16s) before giving up.
  static Future<T> _withRateLimitRetry<T>(Future<T> Function() call) async {
    for (var attempt = 0; ; attempt++) {
      try {
        return await call();
      } catch (error) {
        if (!isRateLimitError(error) || attempt >= _maxRetries) rethrow;
        final delay = Duration(seconds: 2 << attempt);
        debugPrint('Gmail rate limited; retrying in ${delay.inSeconds}s');
        await Future<void>.delayed(delay);
      }
    }
  }

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _signIn.initialize(
      clientId: kIsWeb ? googleOAuthWebClientId : null,
      serverClientId: kIsWeb ? null : googleOAuthWebClientId,
    );
    _initialized = true;
  }

  _ParsedBankMessage _parseMessage(Message message) {
    final subject = _header(message, 'Subject');
    final sender = _header(message, 'From');
    final body = _messageText(message.payload);
    final snippet = message.snippet ?? '';
    final searchable = '$subject\n$sender\n$body\n$snippet'
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&');
    final timestamp = int.tryParse(message.internalDate ?? '');
    final date = timestamp == null
        ? DateTime.now()
        : DateTime.fromMillisecondsSinceEpoch(timestamp);
    if (!sender.toLowerCase().contains(bankSender)) {
      return _ParsedBankMessage(observedAt: date);
    }

    final balance = _findBalance(searchable);
    final parsed = _findGolomtTransaction(searchable);

    if (parsed == null) {
      return _ParsedBankMessage(balance: balance, observedAt: date);
    }

    final lower = searchable.toLowerCase();
    final income = parsed.$2;
    final transaction = BankTransaction(
      gmailMessageId: message.id ?? '${date.microsecondsSinceEpoch}',
      title: _findDescription(searchable) ??
          (subject.isEmpty ? 'Golomt Bank' : subject.trim()),
      description: _cleanSender(sender),
      category: income ? 'Income' : _categoryFor(lower),
      date: date,
      amount: income ? parsed.$1 : -parsed.$1,
      currency: 'MNT',
      emailSubject: subject.isEmpty ? null : subject,
      emailSender: sender.isEmpty ? null : sender,
      emailSnippet: snippet.isEmpty ? null : snippet,
    );

    return _ParsedBankMessage(
      transaction: transaction,
      balance: balance,
      observedAt: date,
    );
  }

  static (double, bool)? _findGolomtTransaction(String text) {
    final match = _transactionAmountPattern.firstMatch(text);
    if (match == null) return null;
    final amount = _parseMoney(match.group(2));
    if (amount == null || amount == 0) return null;

    final lower = text.toLowerCase();
    final bool income;
    if (lower.contains('has been credited')) {
      income = true;
    } else if (lower.contains('has been debited')) {
      income = false;
    } else if (match.group(1) == '+') {
      income = true;
    } else if (match.group(1) == '-') {
      income = false;
    } else {
      return null;
    }
    return (amount.abs(), income);
  }

  static double? _findBalance(String text) {
    final match = _balancePattern.firstMatch(text);
    return match == null ? null : _parseMoney(match.group(1));
  }

  static String? _findDescription(String text) {
    final match = _descriptionPattern.firstMatch(text);
    final value = match?.group(1)?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  static String _header(Message message, String name) {
    for (final header
        in message.payload?.headers ?? const <MessagePartHeader>[]) {
      if (header.name?.toLowerCase() == name.toLowerCase()) {
        return header.value ?? '';
      }
    }
    return '';
  }

  static String _messageText(MessagePart? part) {
    if (part == null) return '';
    final data = part.body?.data;
    if (data != null && data.isNotEmpty) {
      try {
        final normalized = base64Url.normalize(data);
        final decoded = utf8.decode(
          base64Url.decode(normalized),
          allowMalformed: true,
        );
        if (part.mimeType == 'text/html') {
          return decoded.replaceAll(RegExp('<[^>]*>'), ' ');
        }
        return decoded;
      } on FormatException catch (_) {}
    }
    return (part.parts ?? const <MessagePart>[])
        .map(_messageText)
        .where((value) => value.isNotEmpty)
        .join('\n');
  }

  static double? _parseMoney(String? raw) {
    if (raw == null) return null;
    var cleaned = raw.replaceAll(RegExp(r'[^0-9,.+-]'), '');
    if (cleaned.isEmpty) return null;
    final comma = cleaned.lastIndexOf(',');
    final dot = cleaned.lastIndexOf('.');
    final separator = comma > dot ? comma : dot;
    if (separator >= 0) {
      final fractionalDigits = cleaned.length - separator - 1;
      if (fractionalDigits == 2) {
        final whole = cleaned
            .substring(0, separator)
            .replaceAll(RegExp(r'[,.]'), '');
        final fraction = cleaned.substring(separator + 1);
        cleaned = '$whole.$fraction';
      } else {
        cleaned = cleaned.replaceAll(RegExp(r'[,.]'), '');
      }
    }
    return double.tryParse(cleaned);
  }

  static String _cleanSender(String sender) {
    final angle = sender.indexOf('<');
    return (angle == -1 ? sender : sender.substring(0, angle))
        .replaceAll('"', '')
        .trim();
  }

  static String _categoryFor(String text) {
    if (RegExp(
      r'coffee|cafe|restaurant|food|dining|кофе|ресторан|хоол',
    ).hasMatch(text)) {
      return 'Dining';
    }
    if (RegExp(r'market|grocery|supermarket|дэлгүүр|хүнс').hasMatch(text)) {
      return 'Groceries';
    }
    if (RegExp(
      r'taxi|uber|bus|metro|fuel|transport|такси|шатахуун|автобус',
    ).hasMatch(text)) {
      return 'Transport';
    }
    if (RegExp(r'rent|mortgage|utility|electric|internet').hasMatch(text)) {
      return 'Bills';
    }
    return 'Bank activity';
  }

  static final _transactionAmountPattern = RegExp(
    r'transaction\s+amount[^0-9+\-\n]{0,20}([+-])?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final _balancePattern = RegExp(
    r'(?:available\s+balance|current\s+balance|balance|үлдэгдэл)[^0-9+\-\n]{0,20}([+-]?[0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final _descriptionPattern = RegExp(
    r'(?:transaction\s+)?(?:description|remarks?|гүйлгээний\s+утга)\s*:\s*([^\n]{1,80}?)(?=\s{2,}|\n|$|\s+[A-Z][a-z]+(?:\s+[a-z]+)?\s*:)',
    caseSensitive: false,
  );
}

class GmailSetupException implements Exception {
  const GmailSetupException(this.message);

  final String message;

  @override
  String toString() => message;
}

class _ParsedBankMessage {
  const _ParsedBankMessage({
    this.transaction,
    this.balance,
    required this.observedAt,
  });

  final BankTransaction? transaction;
  final double? balance;
  final DateTime observedAt;
}
