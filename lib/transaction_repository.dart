import 'package:supabase_flutter/supabase_flutter.dart';

import 'bank_account.dart';
import 'bank_account_repository.dart';
import 'bank_transaction.dart';
import 'categorizer.dart';
import 'finance_insights.dart';
import 'gmail_service.dart';
import 'savings_account.dart';
import 'savings_repository.dart';

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.transactions,
    required this.categorySpending,
    required this.todaySpent,
    required this.todayTransactionCount,
    required this.monthSpent,
    required this.monthTransactionCount,
    this.todayIncome = 0,
    this.monthIncome = 0,
    this.monthIncomeCount = 0,
    this.currentBalance,
    this.balanceCurrency = 'MNT',
    this.lastSyncedAt,
    this.bankAccounts = const [],
    this.bankAccountsSetupNeeded = false,
    this.bankAccountsLoadFailed = false,
    this.history = const [],
    this.savingsAccounts = const [],
    this.savingsSetupNeeded = false,
    this.savingsError,
    FinanceInsights? insights,
  }) : _insights = insights;

  final List<BankTransaction> transactions;
  final Map<String, double> categorySpending;
  final double? currentBalance;
  final String balanceCurrency;
  final double todaySpent;
  final int todayTransactionCount;
  final double monthSpent;
  final int monthTransactionCount;
  final double todayIncome;
  final double monthIncome;
  final int monthIncomeCount;
  final DateTime? lastSyncedAt;
  final List<BankAccountConfig> bankAccounts;
  final bool bankAccountsSetupNeeded;
  final bool bankAccountsLoadFailed;

  final List<BankTransaction> history;
  final List<SavingsAccount> savingsAccounts;

  final bool savingsSetupNeeded;
  final String? savingsError;
  final FinanceInsights? _insights;

  FinanceInsights get insights => _insights ?? FinanceInsights.empty();

  double get savingsTotal =>
      savingsAccounts.fold<double>(0, (sum, account) => sum + account.balance);
}

class TransactionRepository {
  TransactionRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  User get _requiredUser {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in before accessing transactions.');
    }
    return user;
  }

  Future<DashboardSnapshot> loadDashboard() async {
    final user = _requiredUser;
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final todayStart = DateTime(now.year, now.month, now.day);
    final historyStart = DateTime(now.year, now.month - 3);
    final results = await Future.wait<dynamic>([
      _client
          .from('transactions')
          .select(_transactionColumns)
          .eq('user_id', user.id)
          .order('transacted_at', ascending: false)
          .limit(50),
      _client.rpc('get_dashboard_summary'),
      _client
          .from('transactions')
          .select(_transactionColumns)
          .eq('user_id', user.id)
          .gte('transacted_at', historyStart.toUtc().toIso8601String())
          .order('transacted_at', ascending: false)
          .limit(1000),
      _client
          .from('sync_state')
          .select('last_sync_at')
          .eq('user_id', user.id)
          .maybeSingle()
          .catchError((_) => null),
      _client
          .from('transactions')
          .select('amount,transacted_at')
          .eq('user_id', user.id)
          .gt('amount', 0)
          .gte('transacted_at', monthStart.toUtc().toIso8601String()),
      _loadSavings(),
      _loadBankAccounts(),
    ]);

    final incomeRows = (results[4] as List).cast<Map<String, dynamic>>();
    var monthIncome = 0.0;
    var todayIncome = 0.0;
    for (final row in incomeRows) {
      final amount = _asDouble(row['amount']);
      monthIncome += amount;
      final date = _asDate(row['transacted_at'])?.toLocal();
      if (date != null && !date.isBefore(todayStart)) todayIncome += amount;
    }

    final transactionRows = (results[0] as List).cast<Map<String, dynamic>>();
    final summaryRows = (results[1] as List).cast<Map<String, dynamic>>();
    final historyRows = (results[2] as List).cast<Map<String, dynamic>>();
    final syncState = results[3] as Map<String, dynamic>?;
    final savings = results[5] as _SavingsLoad;
    final bankAccounts = results[6] as _BankAccountsLoad;
    final summary = summaryRows.isEmpty
        ? const <String, dynamic>{}
        : summaryRows.first;

    final configuredBalances = bankAccounts.accounts
        .where((account) => account.syncEnabled)
        .map((account) => account.currentBalance)
        .whereType<double>();
    final double? currentBalance;
    if (bankAccounts.accounts.isNotEmpty) {
      currentBalance = configuredBalances.isEmpty
          ? null
          : configuredBalances.fold<double>(
              0,
              (total, balance) => total + balance,
            );
    } else {
      final legacyBalance = summary['current_balance'];
      currentBalance = legacyBalance == null || bankAccounts.loadFailed
          ? null
          : _asDouble(legacyBalance);
    }
    final history = historyRows.map(_categorizedFromDatabase).toList();
    final savingsTotal = savings.accounts.fold<double>(
      0,
      (sum, account) => sum + account.balance,
    );
    final insights = FinanceInsights.compute(
      history: history,
      bankBalance: currentBalance,
      savingsTotal: savingsTotal,
      now: now,
    );

    return DashboardSnapshot(
      transactions: transactionRows.map(_categorizedFromDatabase).toList(),
      categorySpending: {
        for (final category in insights.thisMonth)
          category.name: category.monthTotal,
      },
      history: history,
      insights: insights,
      savingsAccounts: savings.accounts,
      savingsSetupNeeded: savings.setupNeeded,
      savingsError: savings.error,
      currentBalance: currentBalance,
      balanceCurrency: summary['balance_currency'] as String? ?? 'MNT',
      todaySpent: _asDouble(summary['today_spent']),
      todayTransactionCount: _asInt(summary['today_transaction_count']),
      monthSpent: _asDouble(summary['month_spent']),
      monthTransactionCount: _asInt(summary['month_transaction_count']),
      todayIncome: todayIncome,
      monthIncome: monthIncome,
      monthIncomeCount: incomeRows.length,
      lastSyncedAt: _asDate(
        syncState?['last_sync_at'] ?? summary['last_synced_at'],
      ),
      bankAccounts: bankAccounts.accounts,
      bankAccountsSetupNeeded: bankAccounts.setupNeeded,
      bankAccountsLoadFailed: bankAccounts.loadFailed,
    );
  }

  static const _transactionColumns =
      'id,account_id,gmail_message_id,merchant_name,description,amount,currency,'
      'category,transacted_at,source,email_subject,email_sender,email_snippet,accounts(name)';

  static BankTransaction _categorizedFromDatabase(Map<String, dynamic> row) =>
      TransactionCategorizer.enrich(BankTransaction.fromDatabase(row));

  Future<_SavingsLoad> _loadSavings() async {
    try {
      final accounts = await SavingsRepository(client: _client).loadAccounts();
      return _SavingsLoad(accounts: accounts);
    } catch (error) {
      if (SavingsRepository.isMissingTables(error)) {
        return const _SavingsLoad(setupNeeded: true);
      }
      return _SavingsLoad(
        error: error is PostgrestException
            ? error.message
            : 'Could not load savings accounts.',
      );
    }
  }

  Future<_BankAccountsLoad> _loadBankAccounts() async {
    try {
      return _BankAccountsLoad(
        accounts: await BankAccountRepository(client: _client).loadAccounts(),
      );
    } catch (error) {
      return BankAccountRepository.needsMigration(error)
          ? const _BankAccountsLoad(setupNeeded: true)
          : const _BankAccountsLoad(loadFailed: true);
    }
  }

  Future<GmailSyncResult?> syncGmail() async {
    final user = _requiredUser;
    final gmail = GmailService.instance;
    List<BankAccountConfig> savedAccounts;
    try {
      savedAccounts = await BankAccountRepository(client: _client)
          .loadAccounts();
    } catch (error) {
      if (!BankAccountRepository.needsMigration(error)) rethrow;
      savedAccounts = const [];
    }
    final legacy = savedAccounts.isEmpty;
    final accounts = legacy
        ? [BankAccountConfig.legacy]
        : savedAccounts.where((account) => account.syncEnabled).toList();
    if (accounts.isEmpty) return null;

    final gmailAccount = gmail.isConnected
        ? gmail.account!
        : await gmail.connect();
    if (_client.auth.currentUser?.id != user.id) {
      throw const AuthException('The signed-in user changed during sync.');
    }
    final syncState = await _client
        .from('sync_state')
        .select('last_sync_at,gmail_email,search_query')
        .eq('user_id', user.id)
        .maybeSingle();
    final startedAt = DateTime.now().toUtc();
    final cutoff = startedAt.subtract(const Duration(days: 90));
    DateTime? previousScan;
    if (syncState?['gmail_email'] == gmailAccount.email) {
      if (legacy) {
        final sender = BankAccountConfig.legacy.sender;
        if ((syncState?['search_query'] as String?)?.startsWith(
              'from:$sender ',
            ) ??
            false) {
          previousScan = _asDate(syncState?['last_sync_at']);
        }
      } else if (accounts.every((account) => account.lastSyncedAt != null)) {
        previousScan = accounts
            .map((account) => account.lastSyncedAt!)
            .reduce(
              (earliest, date) => date.isBefore(earliest) ? date : earliest,
            );
      }
    }
    final after = previousScan?.subtract(const Duration(days: 1));

    try {
      final result = await gmail.syncBankTransactions(
        accounts: accounts,
        afterSeconds: after != null && after.isAfter(cutoff)
            ? after.millisecondsSinceEpoch ~/ 1000
            : null,
      );
      if (_client.auth.currentUser?.id != user.id ||
          gmail.account != gmailAccount) {
        throw const AuthException('The signed-in account changed during sync.');
      }
      if (legacy) {
        await _saveLegacySync(user.id, gmailAccount.email, startedAt, result);
      } else {
        await _client.rpc(
          'save_configured_gmail_sync',
          params: {
            'p_user_id': user.id,
            'p_started_at': startedAt.toIso8601String(),
            'p_gmail_email': gmailAccount.email,
            'p_query': result.searchQuery,
            'p_messages_scanned': result.messagesScanned,
            'p_accounts': [
              for (final account in accounts)
                {
                  'id': account.id,
                  'revision': account.revision,
                  'balance': result.balances[account.id]?.amount,
                  'observed_at': result.balances[account.id]?.observedAt
                      .toUtc()
                      .toIso8601String(),
                },
            ],
            'p_transactions': [
              for (final transaction in result.transactions)
                transaction.toDatabase(userId: user.id),
            ],
          },
        );
      }
      return result;
    } catch (error) {
      if (_client.auth.currentUser?.id == user.id)
        await _saveSyncError(user.id, error);
      rethrow;
    }
  }

  Future<void> _saveLegacySync(
    String userId,
    String gmailEmail,
    DateTime startedAt,
    GmailSyncResult result,
  ) async {
    final now = startedAt.toIso8601String();
    final balance = result.balances[BankAccountConfig.legacy.id]?.amount;
    final account = await _client
        .from('accounts')
        .upsert({
          'user_id': userId,
          'name': BankAccountConfig.legacy.name,
          'bank_name': gmailEmail,
          'currency': 'MNT',
          if (balance != null) 'current_balance': balance,
          'last_synced_at': now,
          'updated_at': now,
        }, onConflict: 'user_id,name')
        .select('id')
        .single();
    final accountId = account['id'] as String;
    if (result.transactions.isNotEmpty) {
      await _client.from('transactions').upsert([
        for (final transaction in result.transactions)
          transaction.toDatabase(userId: userId, accountId: accountId),
      ], onConflict: 'user_id,gmail_message_id');
    }
    await _client.from('sync_state').upsert({
      'user_id': userId,
      'gmail_email': gmailEmail,
      'search_query': result.searchQuery,
      'last_sync_at': now,
      'sync_status': 'success',
      'last_error': null,
      'messages_scanned': result.messagesScanned,
      'updated_at': now,
    });
  }

  Future<void> _saveSyncError(String userId, Object error) async {
    try {
      final message = error.toString();
      await _client
          .from('sync_state')
          .update({
            'sync_status': 'error',
            'last_error': message.length > 500
                ? message.substring(0, 500)
                : message,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('user_id', userId);
    } catch (_) {}
  }

  static double _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _asDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}

class _BankAccountsLoad {
  const _BankAccountsLoad({
    this.accounts = const [],
    this.setupNeeded = false,
    this.loadFailed = false,
  });

  final List<BankAccountConfig> accounts;
  final bool setupNeeded;
  final bool loadFailed;
}

class _SavingsLoad {
  const _SavingsLoad({
    this.accounts = const [],
    this.setupNeeded = false,
    this.error,
  });

  final List<SavingsAccount> accounts;
  final bool setupNeeded;
  final String? error;
}
