enum BankPreset {
  golomt('alert@golomtbank.com'),
  khan,
  tdb,
  xac,
  state,
  other;

  const BankPreset([this.defaultSender]);

  final String? defaultSender;
}

class BankAccountConfig {
  const BankAccountConfig({
    required this.id,
    required this.name,
    required this.bank,
    required this.sender,
    this.accountSuffix,
    this.syncEnabled = true,
    this.currentBalance,
    this.lastSyncedAt,
    this.revision,
  });

  factory BankAccountConfig.fromDatabase(Map<String, dynamic> row) {
    return BankAccountConfig(
      id: row['id'] as String,
      name: row['name'] as String,
      bank: BankPreset.values.byName(row['bank_code'] as String),
      sender: row['gmail_sender'] as String,
      accountSuffix: row['account_suffix'] as String?,
      syncEnabled: row['bank_sync_enabled'] as bool,
      currentBalance: (row['current_balance'] as num?)?.toDouble(),
      lastSyncedAt: DateTime.tryParse(row['last_synced_at'] as String? ?? ''),
      revision: row['updated_at'] as String,
    );
  }

  static final legacy = BankAccountConfig(
    id: '',
    name: 'Gmail imports',
    bank: BankPreset.golomt,
    sender: BankPreset.golomt.defaultSender!,
  );

  static final addressPattern = RegExp(
    r'^[a-z0-9][a-z0-9._+%-]{0,63}@(?:[a-z0-9-]+\.)+[a-z0-9-]+$',
  );

  final String id;
  final String name;
  final BankPreset bank;
  final String sender;
  final String? accountSuffix;
  final bool syncEnabled;
  final double? currentBalance;
  final DateTime? lastSyncedAt;
  final String? revision;
}
