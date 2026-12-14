import 'package:supabase_flutter/supabase_flutter.dart';

import 'bank_account.dart';

class BankAccountRepository {
  BankAccountRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String get _userId =>
      _client.auth.currentUser?.id ??
      (throw const AuthException('Sign in before using bank accounts.'));

  Future<List<BankAccountConfig>> loadAccounts() async {
    final rows = await _client
        .from('accounts')
        .select(
          'id,name,bank_code,gmail_sender,account_suffix,bank_sync_enabled,'
          'current_balance,last_synced_at,updated_at',
        )
        .eq('user_id', _userId)
        .not('bank_code', 'is', null)
        .order('created_at');
    return rows.map(BankAccountConfig.fromDatabase).toList();
  }

  Future<void> saveAccount({
    BankAccountConfig? existing,
    required String name,
    required BankPreset bank,
    required String sender,
    required String? accountSuffix,
    required bool syncEnabled,
  }) async {
    final userId = _userId;
    final matchChanged =
        existing != null &&
        (existing.sender != sender ||
            existing.bank != bank ||
            existing.accountSuffix != accountSuffix);
    final values = {
      'name': name,
      'bank_code': bank.name,
      'gmail_sender': sender,
      'account_suffix': accountSuffix,
      'bank_sync_enabled': syncEnabled,
      'currency': 'MNT',
      'updated_at': DateTime.now().toUtc().toIso8601String(),
      if (matchChanged || existing?.syncEnabled != syncEnabled)
        'last_synced_at': null,
      if (matchChanged) ...{
        'current_balance': null,
        'balance_observed_at': null,
      },
    };
    if (existing == null) {
      await _client.from('accounts').insert({...values, 'user_id': userId});
      return;
    }
    await _client
        .from('accounts')
        .update(values)
        .eq('user_id', userId)
        .eq('id', existing.id)
        .eq('updated_at', existing.revision!)
        .select('id')
        .single();
  }

  static bool needsMigration(Object error) =>
      error is PostgrestException &&
      const {'42703', 'PGRST204'}.contains(error.code);
}
