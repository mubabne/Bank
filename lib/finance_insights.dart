import 'bank_transaction.dart';
import 'categorizer.dart';

enum HealthStatus { danger, careful, okay, unknown }

class CategoryStat {
  const CategoryStat({
    required this.name,
    required this.transactions,
    required this.monthTotal,
    required this.monthCount,
    required this.lastMonthTotal,
    required this.averageMonthly,
    required this.shareOfMonth,
    required this.topDescriptions,
  });

  final String name;

  final List<BankTransaction> transactions;
  final double monthTotal;
  final int monthCount;
  final double lastMonthTotal;
  final double averageMonthly;

  final double shareOfMonth;

  final List<DescriptionTotal> topDescriptions;
}

class DescriptionTotal {
  const DescriptionTotal(this.description, this.total, this.count);

  final String description;
  final double total;
  final int count;
}

class FinancialHealth {
  const FinancialHealth({
    required this.status,
    required this.bankBalance,
    required this.savingsTotal,
    required this.availableMoney,
    required this.averageMonthlyExpense,
    required this.averageDailyExpense,
    required this.averageMonthlyIncome,
    required this.daysOfData,
    required this.runwayMonths,
    required this.runwayDays,
    required this.expectedSpendRestOfMonth,
    required this.leftAfterThisMonth,
    required this.monthSpentSoFar,
    required this.paceVsUsual,
  });

  static const dangerBelowMonths = 1.0;

  static const carefulBelowMonths = 3.0;

  final HealthStatus status;

  final double? bankBalance;
  final double savingsTotal;

  final double? availableMoney;
  final double averageMonthlyExpense;
  final double averageDailyExpense;
  final double averageMonthlyIncome;

  final int daysOfData;

  final double? runwayMonths;
  final double? runwayDays;
  final double expectedSpendRestOfMonth;

  final double? leftAfterThisMonth;
  final double monthSpentSoFar;

  final double? paceVsUsual;

  DateTime? moneyLastsUntil(DateTime now) {
    final days = runwayDays;
    if (days == null || days > 3 * 365) return null;
    return now.add(Duration(minutes: (days * 24 * 60).round()));
  }
}

class FinanceInsights {
  const FinanceInsights({
    required this.categories,
    required this.health,
    required this.monthSpendingTotal,
  });

  static const averageWindowDays = 90;

  static const minimumAverageDays = 14;

  static const daysPerMonth = 30.44;

  factory FinanceInsights.empty() => FinanceInsights.compute(
    history: const [],
    bankBalance: null,
    savingsTotal: 0,
  );

  factory FinanceInsights.compute({
    required List<BankTransaction> history,
    required double? bankBalance,
    required double savingsTotal,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final monthStart = DateTime(current.year, current.month);
    final lastMonthStart = DateTime(current.year, current.month - 1);

    final windowLimit = current.subtract(
      const Duration(days: averageWindowDays),
    );
    DateTime? oldest;
    for (final transaction in history) {
      final date = transaction.date.toLocal();
      if (oldest == null || date.isBefore(oldest)) oldest = date;
    }
    final windowStart = oldest == null || oldest.isBefore(windowLimit)
        ? windowLimit
        : oldest;
    final windowDays = oldest == null
        ? 0.0
        : current.difference(windowStart).inMinutes / (24 * 60);
    final averageDays = windowDays < minimumAverageDays
        ? minimumAverageDays.toDouble()
        : windowDays;

    bool inWindow(DateTime date) => !date.isBefore(windowStart);
    bool inMonth(DateTime date) => !date.isBefore(monthStart);
    bool inLastMonth(DateTime date) =>
        !date.isBefore(lastMonthStart) && date.isBefore(monthStart);

    var windowSpending = 0.0;
    var windowIncome = 0.0;
    var monthSpendingForHealth = 0.0;
    final byCategory = <String, List<BankTransaction>>{};

    for (final transaction in history) {
      final date = transaction.date.toLocal();
      if (transaction.isIncome) {
        if (inWindow(date)) windowIncome += transaction.amount;
        continue;
      }
      byCategory.putIfAbsent(transaction.category, () => []).add(transaction);
      if (TransactionCategorizer.nonSpending.contains(transaction.category)) {
        continue;
      }
      final spent = transaction.amount.abs();
      if (inWindow(date)) windowSpending += spent;
      if (inMonth(date)) monthSpendingForHealth += spent;
    }

    final drafts = <_CategoryDraft>[];
    var monthSpendingTotal = 0.0;
    for (final entry in byCategory.entries) {
      final transactions = [...entry.value]
        ..sort((a, b) => b.date.compareTo(a.date));
      var monthTotal = 0.0;
      var monthCount = 0;
      var lastMonthTotal = 0.0;
      var windowTotal = 0.0;
      final descriptions = <String, (String, double, int)>{};
      for (final transaction in transactions) {
        final date = transaction.date.toLocal();
        final spent = transaction.amount.abs();
        if (inMonth(date)) {
          monthTotal += spent;
          monthCount++;
        }
        if (inLastMonth(date)) lastMonthTotal += spent;
        if (inWindow(date)) windowTotal += spent;
        final key = transaction.title.trim().toLowerCase();
        final previous = descriptions[key];
        descriptions[key] = (
          previous?.$1 ?? transaction.title.trim(),
          (previous?.$2 ?? 0.0) + spent,
          (previous?.$3 ?? 0) + 1,
        );
      }
      monthSpendingTotal += monthTotal;
      final top =
          descriptions.values
              .map((item) => DescriptionTotal(item.$1, item.$2, item.$3))
              .toList()
            ..sort((a, b) => b.total.compareTo(a.total));
      drafts.add(
        _CategoryDraft(
          name: entry.key,
          transactions: transactions,
          monthTotal: monthTotal,
          monthCount: monthCount,
          lastMonthTotal: lastMonthTotal,
          averageMonthly: windowTotal / averageDays * daysPerMonth,
          topDescriptions: top.take(5).toList(),
        ),
      );
    }

    final categories =
        drafts
            .map(
              (draft) => CategoryStat(
                name: draft.name,
                transactions: draft.transactions,
                monthTotal: draft.monthTotal,
                monthCount: draft.monthCount,
                lastMonthTotal: draft.lastMonthTotal,
                averageMonthly: draft.averageMonthly,
                shareOfMonth: monthSpendingTotal == 0
                    ? 0
                    : draft.monthTotal / monthSpendingTotal,
                topDescriptions: draft.topDescriptions,
              ),
            )
            .toList()
          ..sort((a, b) {
            final byMonth = b.monthTotal.compareTo(a.monthTotal);
            return byMonth != 0
                ? byMonth
                : b.averageMonthly.compareTo(a.averageMonthly);
          });

    final averageDaily = oldest == null ? 0.0 : windowSpending / averageDays;
    final averageMonthly = averageDaily * daysPerMonth;
    final averageIncome = oldest == null
        ? 0.0
        : windowIncome / averageDays * daysPerMonth;
    final positiveSavings = savingsTotal > 0 ? savingsTotal : 0.0;
    final available = bankBalance == null && positiveSavings == 0
        ? null
        : (bankBalance ?? 0.0) + positiveSavings;

    double? runwayMonths;
    double? runwayDays;
    var status = HealthStatus.unknown;
    if (available != null && averageDaily > 0) {
      final usable = available > 0 ? available : 0.0;
      runwayDays = usable / averageDaily;
      runwayMonths = usable / averageMonthly;
      status = runwayMonths < FinancialHealth.dangerBelowMonths
          ? HealthStatus.danger
          : runwayMonths < FinancialHealth.carefulBelowMonths
          ? HealthStatus.careful
          : HealthStatus.okay;
    }

    final daysInMonth = DateTime(current.year, current.month + 1, 0).day;
    final daysLeftInMonth = daysInMonth - current.day;
    final expectedRest = averageDaily * daysLeftInMonth;
    final daysElapsed = current.difference(monthStart).inMinutes / (24 * 60);
    final expectedByNow = averageDaily * daysElapsed;
    final pace = daysElapsed >= 3 && expectedByNow > 0
        ? monthSpendingForHealth / expectedByNow
        : null;

    return FinanceInsights(
      categories: categories,
      monthSpendingTotal: monthSpendingTotal,
      health: FinancialHealth(
        status: status,
        bankBalance: bankBalance,
        savingsTotal: positiveSavings,
        availableMoney: available,
        averageMonthlyExpense: averageMonthly,
        averageDailyExpense: averageDaily,
        averageMonthlyIncome: averageIncome,
        daysOfData: windowDays.round(),
        runwayMonths: runwayMonths,
        runwayDays: runwayDays,
        expectedSpendRestOfMonth: expectedRest,
        leftAfterThisMonth: available == null ? null : available - expectedRest,
        monthSpentSoFar: monthSpendingForHealth,
        paceVsUsual: pace,
      ),
    );
  }

  final List<CategoryStat> categories;
  final FinancialHealth health;

  final double monthSpendingTotal;

  List<CategoryStat> get thisMonth =>
      categories.where((category) => category.monthTotal > 0).toList();

  CategoryStat? category(String name) {
    for (final category in categories) {
      if (category.name == name) return category;
    }
    return null;
  }
}

class _CategoryDraft {
  const _CategoryDraft({
    required this.name,
    required this.transactions,
    required this.monthTotal,
    required this.monthCount,
    required this.lastMonthTotal,
    required this.averageMonthly,
    required this.topDescriptions,
  });

  final String name;
  final List<BankTransaction> transactions;
  final double monthTotal;
  final int monthCount;
  final double lastMonthTotal;
  final double averageMonthly;
  final List<DescriptionTotal> topDescriptions;
}
