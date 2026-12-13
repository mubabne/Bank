part of '../dashboard_page.dart';

const _carefulColor = Color(0xFFC98A2B);

Color _healthColor(HealthStatus status) => switch (status) {
  HealthStatus.danger => AppColors.coral,
  HealthStatus.careful => _carefulColor,
  HealthStatus.okay => AppColors.primary,
  HealthStatus.unknown => AppColors.muted,
};

IconData _healthIcon(HealthStatus status) => switch (status) {
  HealthStatus.danger => Icons.warning_amber_rounded,
  HealthStatus.careful => Icons.error_outline_rounded,
  HealthStatus.okay => Icons.verified_outlined,
  HealthStatus.unknown => Icons.help_outline_rounded,
};

String _healthTitle(HealthStatus status) => switch (status) {
  HealthStatus.danger => 'Danger zone',
  HealthStatus.careful => 'Be careful',
  HealthStatus.okay => 'You’re okay',
  HealthStatus.unknown => 'Not enough data',
};

String _formatRunway(FinancialHealth health) {
  final days = health.runwayDays;
  final months = health.runwayMonths;
  if (days == null || months == null) return '—';
  if (days < 1) return 'under a day';
  if (months < 1) {
    final whole = days.floor();
    return '$whole ${whole == 1 ? 'day' : 'days'}';
  }
  if (months >= 36) return '3+ years';
  return '${months.toStringAsFixed(1)} months';
}

String _healthMessage(FinancialHealth health) {
  final runway = _formatRunway(health);
  return switch (health.status) {
    HealthStatus.danger =>
      'Your money covers only about $runway of your usual spending. '
          'Cut back or bring in income soon.',
    HealthStatus.careful =>
      'Your money covers about $runway of your usual spending. '
          'Aim for at least 3 months as a safety cushion.',
    HealthStatus.okay =>
      'Your money covers about $runway of your usual spending. '
          'That’s a healthy cushion.',
    HealthStatus.unknown =>
      health.availableMoney == null
          ? 'Sync your inbox so Mailance can read your balance.'
          : 'Not enough spending history yet. Sync your inbox to see '
                'how long your money lasts.',
  };
}

String _signedMoney(double amount, String currency) =>
    formatMoney(amount, currency: currency, sign: amount < 0 ? '-' : '');

String _formatDate(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.health, required this.currency});

  final FinancialHealth health;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final color = _healthColor(health.status);
    final runway = health.runwayMonths;
    final left = health.leftAfterThisMonth;
    final available = health.availableMoney;
    return InkWell(
      key: const Key('healthCard'),
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openHealthDetails(context, health, currency),
      child: _CardShell(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(_healthIcon(health.status), color: color),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'FINANCIAL HEALTH',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .8,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _healthTitle(health.status),
                        style: TextStyle(
                          color: color,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (runway != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatRunway(health),
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        'of runway',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              _healthMessage(health),
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            if (runway != null) ...[
              const SizedBox(height: 14),
              _TinyProgress(
                value: (runway / 6).clamp(0, 1).toDouble(),
                color: color,
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _HealthChip(
                  label: 'Avg spending / month',
                  value: formatMoney(
                    health.averageMonthlyExpense,
                    currency: currency,
                  ),
                ),
                _HealthChip(
                  label: 'Money available',
                  value: available == null
                      ? '—'
                      : _signedMoney(available, currency),
                ),
                _HealthChip(
                  label: 'Left after this month',
                  value: left == null ? '—' : _signedMoney(left, currency),
                  valueColor: left != null && left < 0
                      ? AppColors.coral
                      : AppColors.ink,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthChip extends StatelessWidget {
  const _HealthChip({
    required this.label,
    required this.value,
    this.valueColor = AppColors.ink,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

void _openHealthDetails(
  BuildContext context,
  FinancialHealth health,
  String currency,
) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _HealthDetailPage(health: health, currency: currency),
    ),
  );
}

class _HealthDetailPage extends StatelessWidget {
  const _HealthDetailPage({required this.health, required this.currency});

  final FinancialHealth health;
  final String currency;

  String _pace() {
    final pace = health.paceVsUsual;
    if (pace == null) return 'Too early in the month to tell';
    final percent = ((pace - 1) * 100).round();
    if (percent.abs() < 5) return 'About the same as usual';
    return percent > 0
        ? '$percent% faster than usual'
        : '${-percent}% slower than usual';
  }

  @override
  Widget build(BuildContext context) {
    final color = _healthColor(health.status);
    final now = DateTime.now();
    final lastsUntil = health.moneyLastsUntil(now);
    final available = health.availableMoney;
    final left = health.leftAfterThisMonth;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial health'),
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
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Icon(_healthIcon(health.status), color: color),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _healthTitle(health.status),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (health.runwayMonths != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${_formatRunway(health)} of runway',
                            style: const TextStyle(
                              color: Color(0xFFB8F0D8),
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Text(
                          _healthMessage(health),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .75),
                            fontSize: 14,
                            height: 1.4,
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
                          label: 'Bank balance (from bank emails)',
                          value: health.bankBalance == null
                              ? 'Not available yet'
                              : _signedMoney(health.bankBalance!, currency),
                        ),
                        _DetailRow(
                          label: 'Savings accounts',
                          value: formatMoney(
                            health.savingsTotal,
                            currency: currency,
                          ),
                        ),
                        _DetailRow(
                          label: 'Money available',
                          value: available == null
                              ? 'Not available yet'
                              : _signedMoney(available, currency),
                        ),
                        _DetailRow(
                          label:
                              'Average spending per month (last ${health.daysOfData} days)',
                          value: formatMoney(
                            health.averageMonthlyExpense,
                            currency: currency,
                          ),
                        ),
                        _DetailRow(
                          label: 'Average spending per day',
                          value: formatMoney(
                            health.averageDailyExpense,
                            currency: currency,
                          ),
                        ),
                        _DetailRow(
                          label: 'Spent this month so far',
                          value: formatMoney(
                            health.monthSpentSoFar,
                            currency: currency,
                          ),
                        ),
                        _DetailRow(
                          label: 'Spending pace this month',
                          value: _pace(),
                        ),
                        _DetailRow(
                          label: 'Expected spending for the rest of the month',
                          value: formatMoney(
                            health.expectedSpendRestOfMonth,
                            currency: currency,
                          ),
                        ),
                        _DetailRow(
                          label: 'Left after this month',
                          value: left == null
                              ? 'Not available yet'
                              : _signedMoney(left, currency),
                        ),
                        _DetailRow(
                          label: 'Money lasts until',
                          value: health.runwayDays == null
                              ? 'Not available yet'
                              : lastsUntil == null
                              ? 'More than 3 years'
                              : _formatDate(lastsUntil),
                        ),
                        _DetailRow(
                          label: 'Average income per month',
                          value: formatMoney(
                            health.averageMonthlyIncome,
                            currency: currency,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _CardShell(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'How this is worked out',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        const _HowItWorksLine(
                          'Runway = money available ÷ average monthly spending.',
                        ),
                        const _HowItWorksLine(
                          'Money available = your latest bank balance from the '
                          'bank emails + your Mailance savings accounts.',
                        ),
                        const _HowItWorksLine(
                          'Average spending uses your expenses from up to the '
                          'last 90 days. Moving money into savings or between '
                          'your own accounts doesn’t count as spending.',
                        ),
                        const SizedBox(height: 8),
                        const Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _ThresholdPill(
                              label: 'Under 1 month · Danger',
                              color: AppColors.coral,
                            ),
                            _ThresholdPill(
                              label: '1–3 months · Careful',
                              color: _carefulColor,
                            ),
                            _ThresholdPill(
                              label: '3+ months · Okay',
                              color: AppColors.primary,
                            ),
                          ],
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

class _HowItWorksLine extends StatelessWidget {
  const _HowItWorksLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, size: 6, color: AppColors.muted),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThresholdPill extends StatelessWidget {
  const _ThresholdPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
