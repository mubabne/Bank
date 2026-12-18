import 'dart:convert';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/gmail/v1.dart';

import 'bank_account.dart';
import 'bank_transaction.dart';
import 'categorizer.dart';

const gmailReadonlyScope = 'https://www.googleapis.com/auth/gmail.readonly';

const googleOAuthWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '1034954657947-rto256igsjd879sd027vac1438u6m211.apps.googleusercontent.com',
);

class GmailSyncResult {
  const GmailSyncResult({
    required this.transactions,
    required this.messagesScanned,
    required this.searchQuery,
    required this.balances,
  });

  final List<BankTransaction> transactions;
  final int messagesScanned;
  final String searchQuery;
  final Map<String, BankAlertBalance> balances;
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

  static String bankQuery(
    Iterable<BankAccountConfig> accounts, {
    int? afterSeconds,
  }) {
    final senders = accounts.map((account) => 'from:${account.sender}').toSet();
    final from = senders.length == 1
        ? senders.single
        : '{${senders.join(' ')}}';
    return '$from ${afterSeconds == null ? 'newer_than:90d' : 'after:$afterSeconds'}';
  }

  Future<GmailSyncResult> syncBankTransactions({
    required List<BankAccountConfig> accounts,
    int? afterSeconds,
  }) async {
    final query = bankQuery(accounts, afterSeconds: afterSeconds);
    final api = _gmailApi;
    if (api == null) {
      throw const GmailSetupException(
        'Connect a Gmail account before syncing.',
      );
    }

    final seen = <String>{};
    final transactions = <BankTransaction>[];
    final balances = <String, BankAlertBalance>{};
    String? pageToken;
    do {
      final response = await _withRateLimitRetry(
        () => api.users.messages.list(
          'me',
          q: query,
          maxResults: 500,
          pageToken: pageToken,
        ),
      );
      pageToken = response.nextPageToken;
      final ids = (response.messages ?? const <Message>[])
          .map((message) => message.id)
          .whereType<String>()
          .where(seen.add)
          .toList();
      for (var start = 0; start < ids.length; start += _fetchBatchSize) {
        final end = (start + _fetchBatchSize).clamp(0, ids.length);
        final parsedBatch = await Future.wait(
          ids.sublist(start, end).map((id) async {
            final message = await _withRateLimitRetry(
              () => api.users.messages.get('me', id, format: 'full'),
            );
            return parseBankAlert(message, accounts);
          }),
        );
        for (final alert in parsedBatch.whereType<BankAlert>()) {
          final transaction = alert.transaction;
          if (transaction != null) transactions.add(transaction);
          final balance = alert.balance;
          if (balance != null &&
              (balances[alert.accountId]?.observedAt.isBefore(
                    balance.observedAt,
                  ) ??
                  true)) {
            balances[alert.accountId] = balance;
          }
        }
        if (end < ids.length || pageToken != null) {
          await Future<void>.delayed(_batchPause);
        }
      }
    } while (pageToken != null);

    return GmailSyncResult(
      transactions: transactions,
      messagesScanned: seen.length,
      searchQuery: query,
      balances: balances,
    );
  }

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

  static BankAlert? parseBankAlert(
    Message message,
    List<BankAccountConfig> accounts,
  ) {
    final id = message.id;
    final timestamp = int.tryParse(message.internalDate ?? '');
    if (id == null || timestamp == null) return null;
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final subject = _header(message, 'Subject');
    final sender = _header(message, 'From');
    final address = (_fromAddress.firstMatch(sender)?.group(1) ?? sender)
        .trim()
        .toLowerCase();
    final candidates = accounts
        .where((account) => account.sender == address)
        .toList();
    if (candidates.isEmpty) return null;
    final snippet = message.snippet ?? '';
    final body = _messageText(message.payload);
    final searchable = '$subject\n${body.isEmpty ? snippet : body}'
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&');
    final account = _matchAccount(candidates, searchable);
    if (account == null) return null;
    final isGolomt = account.bank == BankPreset.golomt;
    final golomtText = '$searchable\n$snippet';
    final parsed = isGolomt
        ? _findGolomtTransaction(golomtText)
        : _findLabeledTransaction(searchable);
    final balance = isGolomt || parsed != null
        ? _findBalance(isGolomt ? golomtText : searchable)
        : null;
    final observedBalance = balance == null
        ? null
        : BankAlertBalance(balance, date);
    if (parsed == null) {
      return observedBalance == null
          ? null
          : BankAlert(account.id, balance: observedBalance);
    }

    final income = parsed.$2;
    final bankDescription =
        TransactionCategorizer.descriptionFromEmail(snippet) ??
        _findDescription(searchable);
    final transaction = BankTransaction(
      accountId: account.id,
      gmailMessageId: id,
      title:
          bankDescription ??
          (subject.isEmpty
              ? (isGolomt ? 'Golomt Bank' : account.name)
              : subject.trim()),
      description: _cleanSender(sender),
      category: TransactionCategorizer.categorize(
        isIncome: income,
        description: bankDescription ?? '',
        emailText: '$subject\n$snippet',
      ),
      date: date,
      amount: income ? parsed.$1 : -parsed.$1,
      currency: 'MNT',
      emailSubject: subject.isEmpty ? null : subject,
      emailSender: sender.isEmpty ? null : sender,
      emailSnippet: snippet.isEmpty ? null : snippet,
    );

    return BankAlert(
      account.id,
      transaction: transaction,
      balance: observedBalance,
    );
  }

  static BankAccountConfig? _matchAccount(
    List<BankAccountConfig> candidates,
    String text,
  ) {
    if (candidates.length == 1 && candidates.single.accountSuffix == null) {
      return candidates.single;
    }
    final suffixes = <String>{};
    for (final match in _accountNumber.allMatches(text)) {
      final digits = match.group(1)!.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length >= 4) suffixes.add(digits.substring(digits.length - 4));
    }
    if (suffixes.length != 1) return null;
    final matches = candidates.where(
      (account) => account.accountSuffix == suffixes.single,
    );
    return matches.length == 1 ? matches.single : null;
  }

  static (double, bool)? _findLabeledTransaction(String text) {
    final matches = _labeledAmount.allMatches(text).toList();
    if (matches.length != 1) return null;
    final match = matches.single;
    final currency = (match.group(5) ?? match.group(2))?.toUpperCase();
    if (currency != null && currency != 'MNT' && currency != '₮') return null;
    if (match.group(1) != null && match.group(3) != null) return null;
    final sign = match.group(1) ?? match.group(3);
    final credit = _credit.hasMatch(text) || sign == '+';
    final debit = _debit.hasMatch(text) || sign == '-';
    final amount = _parseMoney(match.group(4));
    if (credit == debit || amount == null || amount == 0) return null;
    return (amount, credit);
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
    if (part.filename?.isNotEmpty ?? false) return '';
    final parts = part.parts ?? const <MessagePart>[];
    if (part.mimeType == 'multipart/alternative') {
      for (final mimeType in ['text/plain', 'text/html']) {
        for (final alternative in parts.where(
          (child) => child.mimeType == mimeType,
        )) {
          final text = _messageText(alternative);
          if (text.trim().isNotEmpty) return text;
        }
      }
    }
    final data = part.body?.data;
    if (data != null && data.isNotEmpty) {
      try {
        final normalized = base64Url.normalize(data);
        final decoded = utf8.decode(
          base64Url.decode(normalized),
          allowMalformed: true,
        );
        if (part.mimeType == 'text/html') {
          return decoded
              .replaceAll(
                RegExp(
                  r'<(?:br\b[^>]*|/(?:p|div|tr|li))>',
                  caseSensitive: false,
                ),
                '\n',
              )
              .replaceAll(RegExp('<[^>]*>'), ' ');
        }
        return decoded;
      } on FormatException catch (_) {}
    }
    return parts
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

  static final _transactionAmountPattern = RegExp(
    r'transaction\s+amount[^0-9+\-\n]{0,20}([+-])?\s*([0-9][0-9,]*(?:\.[0-9]{1,2})?)',
    caseSensitive: false,
  );
  static final _fromAddress = RegExp(r'<([^<>]+)>\s*$');
  static final _accountNumber = RegExp(
    r'(?:(?:^|[\n;|])[ \t]*|\byour[ \t]+)(?:account(?:[ \t]+(?:number|no\.?))?|данс(?:ны[ \t]+дугаар)?)[ \t]*[:#]?[ \t]*([*•xX0-9]+(?:[ \t-]+[*•xX0-9]+)*)(?![A-Za-z0-9*•])',
    caseSensitive: false,
  );
  static final _labeledAmount = RegExp(
    r'(?:^|[\n;|])[ \t]*(?:transaction[ \t]+amount|гүйлгээний[ \t]+дүн)[ \t]*:[ \t]*([+-])?[ \t]*(₮|[A-Z]{3})?[ \t]*([+-])?[ \t]*([0-9][0-9,]*(?:\.[0-9]{1,2})?)(?![0-9.,])[ \t]*(₮|[A-Z]{3}\b)?',
    caseSensitive: false,
  );
  static final _credit = RegExp(
    r'\b(?:has been credited|type\s*:\s*(?:credit|income))\b|төрөл\s*:\s*орлого',
    caseSensitive: false,
  );
  static final _debit = RegExp(
    r'\b(?:has been debited|type\s*:\s*(?:debit|expense))\b|төрөл\s*:\s*зарлага',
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

class BankAlert {
  const BankAlert(this.accountId, {this.transaction, this.balance});

  final String accountId;
  final BankTransaction? transaction;
  final BankAlertBalance? balance;
}

class BankAlertBalance {
  const BankAlertBalance(this.amount, this.observedAt);

  final double amount;
  final DateTime observedAt;
}
