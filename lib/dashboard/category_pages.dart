part of '../dashboard_page.dart';

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.currency,
    required this.averageDays,
  });

  final CategoryStat category;
  final String currency;
  final int averageDays;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final visual = _TransactionVisual.forCategory(category.name);
    final percent = (category.shareOfMonth * 100).round();
    final subtitle = category.monthCount > 0
        ? s.categoryRowSubtitle(category.monthCount, percent)
        : s.categoryRowNothing(
            formatMoney(category.averageMonthly, currency: currency),
          );
    return InkWell(
      key: Key('category-${category.name}'),
      borderRadius: BorderRadius.circular(14),
      onTap: () => _openCategory(context, category, currency, averageDays),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: visual.background,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(visual.icon, color: visual.foreground, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.categoryName(category.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatMoney(category.monthTotal, currency: currency),
                  style: TextStyle(
                    color: category.monthTotal > 0
                        ? AppColors.ink
                        : AppColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
            const SizedBox(height: 9),
            _TinyProgress(
              value: category.shareOfMonth.clamp(0, 1).toDouble(),
              color: visual.foreground,
            ),
          ],
        ),
      ),
    );
  }
}

void _openCategory(
  BuildContext context,
  CategoryStat category,
  String currency,
  int averageDays,
) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _CategoryDetailPage(
        category: category,
        currency: currency,
        averageDays: averageDays,
      ),
    ),
  );
}

class _CategoryDetailPage extends StatelessWidget {
  const _CategoryDetailPage({
    required this.category,
    required this.currency,
    required this.averageDays,
  });

  final CategoryStat category;
  final String currency;
  final int averageDays;

  static const _maxRows = 100;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final visual = _TransactionVisual.forCategory(category.name);
    final transactions = category.transactions.take(_maxRows).toList();
    final change = category.monthTotal - category.lastMonthTotal;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.categoryName(category.name)),
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CardShell(
                    color: AppColors.navy,
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: visual.background,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Icon(visual.icon, color: visual.foreground),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          formatMoney(category.monthTotal, currency: currency),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          s.categoryHeaderCount(category.monthCount),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .72),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _CardShell(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DetailRow(
                          label: s.thisMonth,
                          value: formatMoney(
                            category.monthTotal,
                            currency: currency,
                          ),
                        ),
                        _DetailRow(
                          label: s.lastMonth,
                          value: category.lastMonthTotal == 0
                              ? formatMoney(0, currency: currency)
                              : s.lastMonthCompare(
                                  formatMoney(
                                    category.lastMonthTotal,
                                    currency: currency,
                                  ),
                                  formatMoney(change, currency: currency),
                                  change >= 0,
                                ),
                        ),
                        _DetailRow(
                          label: s.monthlyAverage,
                          value:
                              '${formatMoney(category.averageMonthly, currency: currency)}'
                              '  ${s.lastDays(averageDays)}',
                        ),
                        _DetailRow(
                          label: s.shareOfSpending,
                          value: '${(category.shareOfMonth * 100).round()}%',
                        ),
                      ],
                    ),
                  ),
                  if (category.topDescriptions.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    _CardShell(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            s.whereItGoes,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.groupedByDescription,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          for (final item in category.topDescriptions)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.ink,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    '${item.count}×',
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    formatMoney(item.total, currency: currency),
                                    style: const TextStyle(
                                      color: AppColors.ink,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  _CardShell(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          s.navTransactions,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          category.transactions.length > _maxRows
                              ? s.latestOf(
                                  _maxRows,
                                  category.transactions.length,
                                )
                              : s.inLastFewMonths(category.transactions.length),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 6),
                        if (transactions.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Text(
                              s.noTransactionsInCategory,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          )
                        else
                          ...transactions.indexed.map(
                            (entry) => _TransactionRow(
                              transaction: entry.$2,
                              showDivider: entry.$1 != transactions.length - 1,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
