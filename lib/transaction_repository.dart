import 'package:supabase_flutter/supabase_flutter.dart';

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
    this.lastSearchQuery,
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
  final String? lastSearchQuery;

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
          .select('search_query')
          .maybeSingle()
          .catchError((_) => null),
      _client
          .from('transactions')
          .select('amount,transacted_at')
          .eq('user_id', user.id)
          .gt('amount', 0)
          .gte('transacted_at', monthStart.toUtc().toIso8601String()),
      _loadSavings(),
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
    final summary = summaryRows.isEmpty
        ? const <String, dynamic>{}
        : summaryRows.first;

    final currentBalance = summary['current_balance'] == null
        ? null
        : _asDouble(summary['current_balance']);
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
      lastSyncedAt: _asDate(summary['last_synced_at']),
      lastSearchQuery: syncState?['search_query'] as String?,
    );
  }

  static const _transactionColumns =
      'id,gmail_message_id,merchant_name,description,amount,currency,'
      'category,transacted_at,source,email_subject,email_sender,email_snippet';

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

  Future<void> saveGmailSync(GmailSyncResult result) async {
    final user = _requiredUser;
    final now = DateTime.now().toUtc();
    final gmailEmail = GmailService.instance.account?.email;

    try {
      await _client
          .from('transactions')
          .delete()
          .eq('user_id', user.id)
          .eq('source', 'gmail')
          .or(
            'email_sender.is.null,'
            'email_sender.not.ilike.*${GmailService.bankSender}*',
          );

      final account = await _client
          .from('accounts')
          .upsert({
            'user_id': user.id,
            'name': 'Gmail imports',
            'bank_name': gmailEmail,
            'currency': result.balanceCurrency,
            if (result.currentBalance != null || result.isFullScan)
              'current_balance': result.currentBalance,
            'last_synced_at': now.toIso8601String(),
            'updated_at': now.toIso8601String(),
          }, onConflict: 'user_id,name')
          .select('id')
          .single();

      if (result.transactions.isNotEmpty) {
        final accountId = account['id'] as String;
        await _client
            .from('transactions')
            .upsert(
              result.transactions
                  .map(
                    (transaction) => transaction.toDatabase(
                      userId: user.id,
                      accountId: accountId,
                    ),
                  )
                  .toList(),
              onConflict: 'user_id,gmail_message_id',
            );
      }

      await _client.from('sync_state').upsert({
        'user_id': user.id,
        'gmail_email': gmailEmail,
        'search_query': result.searchQuery,
        'last_sync_at': now.toIso8601String(),
        'sync_status': 'success',
        'last_error': null,
        'messages_scanned': result.messagesScanned,
        'updated_at': now.toIso8601String(),
      });
    } catch (error) {
      await _saveSyncError(user.id, gmailEmail, error);
      rethrow;
    }
  }

  Future<void> _saveSyncError(
    String userId,
    String? gmailEmail,
    Object error,
  ) async {
    try {
      await _client.from('sync_state').upsert({
        'user_id': userId,
        'gmail_email': gmailEmail,
        'sync_status': 'error',
        'last_error': error.toString().substring(
          0,
          error.toString().length > 500 ? 500 : error.toString().length,
        ),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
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
