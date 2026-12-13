import 'package:supabase_flutter/supabase_flutter.dart';

import 'savings_account.dart';

class SavingsRepository {
  SavingsRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const _columns =
      'id,name,goal_type,goal_amount,goal_percent,target_date,currency,'
      'created_at,savings_entries(id,amount,note,created_at)';

  User get _requiredUser {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const AuthException('Sign in before using savings accounts.');
    }
    return user;
  }

  Future<List<SavingsAccount>> loadAccounts() async {
    final user = _requiredUser;
    final rows = await _client
        .from('savings_accounts')
        .select(_columns)
        .eq('user_id', user.id)
        .order('created_at');
    return rows.map(SavingsAccount.fromDatabase).toList();
  }

  Future<SavingsAccount> loadAccount(String id) async {
    final user = _requiredUser;
    final row = await _client
        .from('savings_accounts')
        .select(_columns)
        .eq('user_id', user.id)
        .eq('id', id)
        .single();
    return SavingsAccount.fromDatabase(row);
  }

  Future<void> createAccount({
    required String name,
    required SavingsGoalType goalType,
    double? goalAmount,
    double? goalPercent,
    DateTime? targetDate,
    double startingAmount = 0,
  }) async {
    final user = _requiredUser;
    final created = await _client
        .from('savings_accounts')
        .insert({
          'user_id': user.id,
          'name': name.trim(),
          'goal_type': goalType.databaseValue,
          'goal_amount': goalType == SavingsGoalType.amount ? goalAmount : null,
          'goal_percent': goalType == SavingsGoalType.percent
              ? goalPercent
              : null,
          'target_date': goalType == SavingsGoalType.amount && targetDate != null
              ? _dateOnly(targetDate)
              : null,
          'currency': 'MNT',
        })
        .select('id')
        .single();
    if (startingAmount > 0) {
      await addEntry(
        accountId: created['id'] as String,
        amount: startingAmount,
        note: 'Starting amount',
      );
    }
  }

  Future<void> addEntry({
    required String accountId,
    required double amount,
    String? note,
  }) async {
    final user = _requiredUser;
    await _client.from('savings_entries').insert({
      'user_id': user.id,
      'savings_account_id': accountId,
      'amount': amount,
      'note': (note == null || note.trim().isEmpty) ? null : note.trim(),
    });
  }

  Future<void> deleteAccount(String id) async {
    final user = _requiredUser;
    await _client
        .from('savings_accounts')
        .delete()
        .eq('user_id', user.id)
        .eq('id', id);
  }

  static bool isMissingTables(Object error) {
    if (error is! PostgrestException) return false;
    const setupCodes = {'42P01', '42501', 'PGRST200', 'PGRST205'};
    if (setupCodes.contains(error.code)) return true;
    return error.message.toLowerCase().contains('schema cache');
  }

  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
