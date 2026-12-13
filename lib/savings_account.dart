library;

enum SavingsGoalType {
  amount('amount'),
  percent('percent');

  const SavingsGoalType(this.databaseValue);
  final String databaseValue;

  static SavingsGoalType fromDatabase(String? value) =>
      value == 'percent' ? SavingsGoalType.percent : SavingsGoalType.amount;
}

class SavingsEntry {
  const SavingsEntry({
    required this.amount,
    required this.createdAt,
    this.id,
    this.note,
  });

  factory SavingsEntry.fromDatabase(Map<String, dynamic> row) {
    return SavingsEntry(
      id: row['id'] as String?,
      amount: _asDouble(row['amount']),
      note: row['note'] as String?,
      createdAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  final String? id;
  final double amount;
  final String? note;
  final DateTime createdAt;

  bool get isDeposit => amount >= 0;
}

class SavingsAccount {
  SavingsAccount({
    required this.id,
    required this.name,
    required this.goalType,
    required this.createdAt,
    this.goalAmount,
    this.goalPercent,
    this.targetDate,
    this.currency = 'MNT',
    List<SavingsEntry> entries = const [],
  }) : entries = List.unmodifiable(
         [...entries]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
       );

  factory SavingsAccount.fromDatabase(Map<String, dynamic> row) {
    final entryRows = (row['savings_entries'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    return SavingsAccount(
      id: row['id'] as String,
      name: row['name'] as String? ?? 'Savings',
      goalType: SavingsGoalType.fromDatabase(row['goal_type'] as String?),
      goalAmount: _asNullableDouble(row['goal_amount']),
      goalPercent: _asNullableDouble(row['goal_percent']),
      targetDate: DateTime.tryParse(row['target_date']?.toString() ?? ''),
      currency: row['currency'] as String? ?? 'MNT',
      createdAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '') ??
          DateTime.now(),
      entries: entryRows.map(SavingsEntry.fromDatabase).toList(),
    );
  }

  final String id;
  final String name;
  final SavingsGoalType goalType;
  final double? goalAmount;
  final double? goalPercent;
  final DateTime? targetDate;
  final String currency;
  final DateTime createdAt;

  final List<SavingsEntry> entries;

  bool get isPercentGoal => goalType == SavingsGoalType.percent;

  double get balance =>
      entries.fold<double>(0, (sum, entry) => sum + entry.amount);

  double savedInMonth(DateTime now) {
    final monthStart = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);
    return entries
        .where(
          (entry) =>
              !entry.createdAt.toLocal().isBefore(monthStart) &&
              entry.createdAt.toLocal().isBefore(nextMonth),
        )
        .fold<double>(0, (sum, entry) => sum + entry.amount);
  }

  double? goalTarget({required double averageMonthlyIncome}) {
    if (!isPercentGoal) return goalAmount;
    final percent = goalPercent ?? 0;
    if (percent <= 0 || averageMonthlyIncome <= 0) return null;
    return averageMonthlyIncome * percent / 100;
  }

  double progressAmount(DateTime now) =>
      isPercentGoal ? savedInMonth(now) : balance;

  double? progress({required double averageMonthlyIncome, DateTime? now}) {
    final target = goalTarget(averageMonthlyIncome: averageMonthlyIncome);
    if (target == null || target <= 0) return null;
    final value = progressAmount(now ?? DateTime.now()) / target;
    return value.clamp(0, 1).toDouble();
  }

  bool isTargetDatePassed(DateTime now) {
    final date = targetDate;
    if (date == null) return false;
    return DateTime(now.year, now.month, now.day).isAfter(date);
  }

  double? neededPerMonth(DateTime now) {
    final target = goalAmount;
    final date = targetDate;
    if (isPercentGoal || target == null || date == null) return null;
    final remaining = target - balance;
    if (remaining <= 0) return 0;
    final daysLeft = date.difference(DateTime(now.year, now.month, now.day));
    final monthsLeft = (daysLeft.inDays / 30.44).ceil();
    return remaining / (monthsLeft < 1 ? 1 : monthsLeft);
  }
}

double _asDouble(dynamic value) => _asNullableDouble(value) ?? 0;

double? _asNullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
