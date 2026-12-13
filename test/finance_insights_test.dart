import 'package:bank_app/bank_transaction.dart';
import 'package:bank_app/categorizer.dart';
import 'package:bank_app/finance_insights.dart';
import 'package:bank_app/savings_account.dart';
import 'package:flutter_test/flutter_test.dart';

BankTransaction expense(
  String description,
  double amount,
  DateTime date, {
  String? category,
}) {
  return BankTransaction(
    gmailMessageId: '$description-${date.toIso8601String()}',
    title: description,
    category:
        category ??
        TransactionCategorizer.categorize(
          isIncome: false,
          description: description,
        ),
    date: date,
    amount: -amount,
  );
}

BankTransaction income(double amount, DateTime date) {
  return BankTransaction(
    gmailMessageId: 'income-${date.toIso8601String()}',
    title: 'Цалин',
    category: TransactionCategorizer.income,
    date: date,
    amount: amount,
  );
}

void main() {
  group('TransactionCategorizer', () {
    String categoryOf(String description, {String? emailText}) =>
        TransactionCategorizer.categorize(
          isIncome: false,
          description: description,
          emailText: emailText,
        );

    test('builds categories from Mongolian and English descriptions', () {
      expect(categoryOf('Хоолны газар'), 'Dining');
      expect(categoryOf('QPAY: GS25 Zaisan'), 'Groceries');
      expect(categoryOf('CU 1234'), 'Groceries');
      expect(categoryOf('Такси төлбөр'), 'Transport');
      expect(categoryOf('Автобусны карт'), 'Transport');
      expect(categoryOf('Unitel нэгж'), 'Phone & internet');
      expect(categoryOf('Цахилгааны төлбөр'), 'Bills');
      expect(categoryOf('ШУТИС сургалтын төлбөр'), 'Education');
      expect(categoryOf('NETFLIX.COM'), 'Subscriptions');
      expect(categoryOf('Шилжүүлэг Бат'), 'Transfers');
      expect(categoryOf('Хадгаламж руу'), 'Savings');
      expect(categoryOf('Зээлийн төлбөр'), 'Loans');
    });

    test('understands Golomt POS and payment descriptions', () {
      expect(categoryOf('1861 CU SOPOS'), 'Groceries');
      expect(categoryOf('1861 GS-123POS'), 'Groceries');
      expect(categoryOf('1861 ORGILPOS'), 'Groceries');
      expect(categoryOf('ПИ СИ МОЛЛ ХХК,П'), 'Shopping');
      expect(categoryOf('1861 UBCARPOS'), 'Transport');
      expect(categoryOf('qpay 48315085010'), 'QPay payments');
      expect(categoryOf('SocialPay гүйлгэ'), 'SocialPay');
      expect(categoryOf('INV-261250-ZGPYZ'), 'Invoices');
      expect(categoryOf('4508*****1234:'), 'Transfers');
      expect(categoryOf('МӨНХБАЯР-С БААТА'), 'Transfers');
      expect(categoryOf('ӨӨРИЙН ДАНС ХООР'), 'Own transfers');
    });

    test('restores a description an older import cut short', () {
      const snippet =
          'Your account has been debited Transaction amount: -18688.00 MNT '
          'Transaction date: 2026-12-06 Account number: 210*****07 '
          'Description: 1861 ORGILPOS Balance: 7248.58 MNT © Golomt bank';
      final saved = BankTransaction(
        gmailMessageId: 'm1',
        title: '1861',
        category: 'Bank activity',
        date: DateTime(2026, 12, 6),
        amount: -18688,
        emailSubject: 'Easy Info гүйлгээний мэдээлэл',
        emailSnippet: snippet,
      );
      final enriched = TransactionCategorizer.enrich(saved);
      expect(enriched.title, '1861 ORGILPOS');
      expect(enriched.category, 'Groceries');
      expect(
        TransactionCategorizer.descriptionFromEmail(snippet),
        '1861 ORGILPOS',
      );
    });

    test('matches whole words only where needed', () {
      expect(categoryOf('Cupcake shop'), TransactionCategorizer.other);
      expect(categoryOf('Bat-Erdene'), TransactionCategorizer.other);
    });

    test('ignores template words in the email text', () {
      expect(
        categoryOf(
          '',
          emailText: 'Internet bank transfer. Fee: 0. Available balance',
        ),
        TransactionCategorizer.other,
      );
      expect(
        categoryOf('', emailText: 'Purchase at UNITEL shop'),
        'Phone & internet',
      );
    });

    test('credits are always income', () {
      expect(
        TransactionCategorizer.categorize(
          isIncome: true,
          description: 'Хоол',
        ),
        TransactionCategorizer.income,
      );
    });
  });

  group('FinanceInsights', () {
    final now = DateTime(2026, 12, 15, 12);

    test('averages spending and flags danger under one month', () {
      final history = [
        for (var day = 0; day < 90; day++)
          expense('CU', 30000, now.subtract(Duration(days: day, hours: 1))),
      ];
      final insights = FinanceInsights.compute(
        history: history,
        bankBalance: 500000,
        savingsTotal: 100000,
        now: now,
      );
      final health = insights.health;
      expect(health.averageDailyExpense, closeTo(30000, 600));
      expect(health.averageMonthlyExpense, closeTo(913200, 20000));
      expect(health.availableMoney, 600000);
      expect(health.runwayMonths, closeTo(0.66, 0.02));
      expect(health.status, HealthStatus.danger);
      expect(health.leftAfterThisMonth, lessThan(600000));
    });

    test('three or more months of runway is okay, 1 to 3 is careful', () {
      final history = [
        for (var day = 0; day < 60; day++)
          expense('Такси', 10000, now.subtract(Duration(days: day))),
      ];
      final okay = FinanceInsights.compute(
        history: history,
        bankBalance: 2000000,
        savingsTotal: 0,
        now: now,
      );
      expect(okay.health.status, HealthStatus.okay);

      final careful = FinanceInsights.compute(
        history: history,
        bankBalance: 600000,
        savingsTotal: 0,
        now: now,
      );
      expect(careful.health.status, HealthStatus.careful);
    });

    test('is unknown without a balance or without spending', () {
      final noBalance = FinanceInsights.compute(
        history: [expense('CU', 1000, now)],
        bankBalance: null,
        savingsTotal: 0,
        now: now,
      );
      expect(noBalance.health.status, HealthStatus.unknown);

      final noSpending = FinanceInsights.compute(
        history: const [],
        bankBalance: 100000,
        savingsTotal: 0,
        now: now,
      );
      expect(noSpending.health.status, HealthStatus.unknown);
    });

    test('transfers into savings do not count as spending', () {
      final insights = FinanceInsights.compute(
        history: [
          expense('Хадгаламж', 500000, now.subtract(const Duration(days: 1))),
          expense('CU', 20000, now.subtract(const Duration(days: 1))),
        ],
        bankBalance: 100000,
        savingsTotal: 0,
        now: now,
      );
      expect(insights.health.monthSpentSoFar, 20000);
      expect(insights.category('Savings')?.monthTotal, 500000);
    });

    test('groups categories for this month and last month', () {
      final insights = FinanceInsights.compute(
        history: [
          expense('CU', 5000, DateTime(2026, 12, 3)),
          expense('CU', 7000, DateTime(2026, 12, 10)),
          expense('Хоол', 20000, DateTime(2026, 12, 11)),
          expense('CU', 4000, DateTime(2026, 11, 20)),
          income(1500000, DateTime(2026, 12, 5)),
        ],
        bankBalance: 300000,
        savingsTotal: 0,
        now: now,
      );
      final groceries = insights.category('Groceries')!;
      expect(groceries.monthTotal, 12000);
      expect(groceries.monthCount, 2);
      expect(groceries.lastMonthTotal, 4000);
      expect(groceries.topDescriptions.single.count, 3);
      expect(insights.thisMonth.first.name, 'Dining');
      expect(insights.monthSpendingTotal, 32000);
      expect(insights.category('Income'), isNull);
    });
  });

  group('SavingsAccount', () {
    final now = DateTime(2026, 12, 15);

    test('amount goal progress and monthly need', () {
      final account = SavingsAccount(
        id: 'a',
        name: 'Laptop',
        goalType: SavingsGoalType.amount,
        goalAmount: 3000000,
        targetDate: DateTime(2027, 6, 15),
        createdAt: DateTime(2026, 10, 1),
        entries: [
          SavingsEntry(amount: 1000000, createdAt: DateTime(2026, 10, 2)),
          SavingsEntry(amount: 500000, createdAt: DateTime(2026, 12, 2)),
        ],
      );
      expect(account.balance, 1500000);
      expect(account.progress(averageMonthlyIncome: 0, now: now), 0.5);
      expect(account.neededPerMonth(now), closeTo(250000, 1));
    });

    test('percent goal uses average income and this month only', () {
      final account = SavingsAccount(
        id: 'b',
        name: 'Emergency',
        goalType: SavingsGoalType.percent,
        goalPercent: 20,
        createdAt: DateTime(2026, 10, 1),
        entries: [
          SavingsEntry(amount: 400000, createdAt: DateTime(2026, 11, 2)),
          SavingsEntry(amount: 150000, createdAt: DateTime(2026, 12, 2)),
        ],
      );
      expect(account.goalTarget(averageMonthlyIncome: 1500000), 300000);
      expect(account.savedInMonth(now), 150000);
      expect(account.progress(averageMonthlyIncome: 1500000, now: now), 0.5);
      expect(account.progress(averageMonthlyIncome: 0, now: now), isNull);
    });
  });
}
