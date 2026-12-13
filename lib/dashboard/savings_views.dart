part of '../dashboard_page.dart';

double? _parseAmount(String text) {
  final cleaned = text.replaceAll(RegExp(r"[\s,'₮%]"), '');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

String _formatPercent(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(1);

(String, String) _savingsSummary(
  SavingsAccount account, {
  required double averageMonthlyIncome,
  required DateTime now,
}) {
  final currency = account.currency;
  if (account.isPercentGoal) {
    final percent = _formatPercent(account.goalPercent ?? 0);
    final target = account.goalTarget(
      averageMonthlyIncome: averageMonthlyIncome,
    );
    final saved = account.savedInMonth(now);
    final goalLine = 'Save $percent% of income every month';
    final progressLine = target == null
        ? 'Sync your income to set this month’s target'
        : saved >= target
        ? 'Monthly target reached · '
              '${formatMoney(saved, currency: currency)} this month'
        : '${_signedMoney(saved, currency)} of '
              '${formatMoney(target, currency: currency)} this month';
    return (goalLine, progressLine);
  }

  final goal = account.goalAmount ?? 0;
  final date = account.targetDate;
  final goalLine =
      'Goal ${formatMoney(goal, currency: currency)}'
      '${date == null ? '' : ' by ${_formatDate(date)}'}';
  final progress = account.progress(
    averageMonthlyIncome: averageMonthlyIncome,
    now: now,
  );
  final percent = ((progress ?? 0) * 100).floor();
  final needed = account.neededPerMonth(now);
  final String progressLine;
  if (account.balance >= goal && goal > 0) {
    progressLine = 'Goal reached';
  } else if (account.isTargetDatePassed(now)) {
    progressLine = '$percent% reached · target date passed';
  } else if (needed != null && needed > 0) {
    progressLine =
        '$percent% reached · save '
        '${formatMoney(needed, currency: currency)}/month';
  } else {
    progressLine = '$percent% reached';
  }
  return (goalLine, progressLine);
}

class _SavingsSection extends StatelessWidget {
  const _SavingsSection({required this.snapshot, required this.onChanged});

  final DashboardSnapshot snapshot;
  final Future<void> Function() onChanged;

  double get _averageIncome =>
      snapshot.insights.health.averageMonthlyIncome;

  Future<void> _create(BuildContext context) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            _CreateSavingsPage(averageMonthlyIncome: _averageIncome),
      ),
    );
    if (created == true) await onChanged();
  }

  void _open(BuildContext context, SavingsAccount account) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _SavingsDetailPage(
          account: account,
          averageMonthlyIncome: _averageIncome,
          onChanged: onChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accounts = snapshot.savingsAccounts;
    final now = DateTime.now();
    final subtitle = accounts.isEmpty
        ? 'Set a goal and track your progress.'
        : '${formatMoney(snapshot.savingsTotal, currency: snapshot.balanceCurrency)} '
              'saved in ${accounts.length} '
              '${accounts.length == 1 ? 'account' : 'accounts'}';
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Savings accounts',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              if (!snapshot.savingsSetupNeeded)
                FilledButton.icon(
                  key: const Key('newSavingsButton'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onPressed: () => _create(context),
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text('New'),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (snapshot.savingsSetupNeeded)
            _NoteBox(
              icon: Icons.build_circle_outlined,
              text:
                  'Savings needs a one-time database update. In Supabase, open '
                  'SQL Editor and run '
                  'supabase/migrations/20261213_savings_accounts.sql, '
                  'then tap Check again.',
              actionLabel: 'Check again',
              onAction: onChanged,
            )
          else if (snapshot.savingsError != null)
            _NoteBox(
              icon: Icons.cloud_off_outlined,
              text: snapshot.savingsError!,
              color: AppColors.coral,
              actionLabel: 'Try again',
              onAction: onChanged,
            )
          else if (accounts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No savings accounts yet. Create one with a target amount '
                'or a percentage of your income.',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          else
            ...accounts.indexed.map((entry) {
              final account = entry.$2;
              final (goalLine, progressLine) = _savingsSummary(
                account,
                averageMonthlyIncome: _averageIncome,
                now: now,
              );
              return _SavingsTile(
                account: account,
                goalLine: goalLine,
                progressLine: progressLine,
                progress:
                    account.progress(
                      averageMonthlyIncome: _averageIncome,
                      now: now,
                    ) ??
                    0.0,
                showDivider: entry.$1 != accounts.length - 1,
                onTap: () => _open(context, account),
              );
            }),
        ],
      ),
    );
  }
}

class _NoteBox extends StatelessWidget {
  const _NoteBox({
    required this.icon,
    required this.text,
    this.color = AppColors.primary,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final Color color;
  final String? actionLabel;
  final Future<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          if (actionLabel != null && onAction != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => unawaited(onAction!()),
                child: Text(actionLabel!),
              ),
            ),
        ],
      ),
    );
  }
}

class _SavingsTile extends StatelessWidget {
  const _SavingsTile({
    required this.account,
    required this.goalLine,
    required this.progressLine,
    required this.progress,
    required this.showDivider,
    required this.onTap,
  });

  final SavingsAccount account;
  final String goalLine;
  final String progressLine;
  final double progress;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          key: Key('savings-${account.id}'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.savings_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            account.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            goalLine,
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
                    const SizedBox(width: 10),
                    Text(
                      _signedMoney(account.balance, account.currency),
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.muted,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _TinyProgress(value: progress, color: AppColors.primary),
                const SizedBox(height: 7),
                Text(
                  progressLine,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}

class _CreateSavingsPage extends StatefulWidget {
  const _CreateSavingsPage({required this.averageMonthlyIncome});

  final double averageMonthlyIncome;

  @override
  State<_CreateSavingsPage> createState() => _CreateSavingsPageState();
}

class _CreateSavingsPageState extends State<_CreateSavingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _goalController = TextEditingController();
  final _startController = TextEditingController();
  final _repository = SavingsRepository();
  SavingsGoalType _goalType = SavingsGoalType.amount;
  DateTime? _targetDate;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _goalController.dispose();
    _startController.dispose();
    super.dispose();
  }

  bool get _isPercent => _goalType == SavingsGoalType.percent;

  String? _validateGoal(String? value) {
    final number = _parseAmount(value ?? '');
    if (number == null || number <= 0) {
      return _isPercent ? 'Enter a percentage' : 'Enter a target amount';
    }
    if (_isPercent && number > 100) return 'Use a number from 1 to 100';
    return null;
  }

  String? _validateStart(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = _parseAmount(value);
    if (number == null || number < 0) return 'Enter an amount, or leave empty';
    return null;
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? today.add(const Duration(days: 180)),
      firstDate: today.add(const Duration(days: 1)),
      lastDate: today.add(const Duration(days: 3650)),
      helpText: 'Reach the goal by',
    );
    if (picked != null && mounted) setState(() => _targetDate = picked);
  }

  Future<void> _submit() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    final goal = _parseAmount(_goalController.text)!;
    final start = _parseAmount(_startController.text) ?? 0;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _repository.createAccount(
        name: _nameController.text,
        goalType: _goalType,
        goalAmount: _isPercent ? null : goal,
        goalPercent: _isPercent ? goal : null,
        targetDate: _isPercent ? null : _targetDate,
        startingAmount: start,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error, stack) {
      debugPrint('createSavingsAccount failed: $error\n$stack');
      if (!mounted) return;
      setState(
        () => _error = SavingsRepository.isMissingTables(error)
            ? 'Run the savings database update in Supabase first.'
            : error is PostgrestException
            ? error.message
            : 'Could not create the savings account. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final income = widget.averageMonthlyIncome;
    final percentHelp = income > 0
        ? 'Each month Mailance checks what you add against this share of '
              'your average income (${formatMoney(income)}/month).'
        : 'Each month Mailance checks what you add against this share of '
              'your income, once income shows up in your synced emails.';
    return Scaffold(
      appBar: AppBar(
        title: const Text('New savings account'),
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _CardShell(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            key: const Key('savingsNameField'),
                            controller: _nameController,
                            maxLength: 60,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Name',
                              hintText: 'Emergency fund, new laptop…',
                            ),
                            validator: (value) =>
                                (value == null || value.trim().isEmpty)
                                ? 'Give it a name'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Goal',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<SavingsGoalType>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(
                                value: SavingsGoalType.amount,
                                icon: Icon(Icons.flag_outlined),
                                label: Text('Target amount'),
                              ),
                              ButtonSegment(
                                value: SavingsGoalType.percent,
                                icon: Icon(Icons.percent_rounded),
                                label: Text('% of income'),
                              ),
                            ],
                            selected: {_goalType},
                            onSelectionChanged: (selection) => setState(() {
                              _goalType = selection.first;
                              _goalController.clear();
                            }),
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            key: const Key('savingsGoalField'),
                            controller: _goalController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: _isPercent
                                  ? 'Percent of monthly income'
                                  : 'Target amount',
                              hintText: _isPercent ? '20' : '5,000,000',
                              suffixText: _isPercent ? '%' : '₮',
                              helperText: _isPercent ? percentHelp : null,
                              helperMaxLines: 3,
                            ),
                            validator: _validateGoal,
                          ),
                          if (!_isPercent) ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _pickDate,
                                    icon: const Icon(Icons.event_outlined),
                                    label: Text(
                                      _targetDate == null
                                          ? 'Add a target date (optional)'
                                          : 'Reach it by ${_formatDate(_targetDate!)}',
                                    ),
                                  ),
                                ),
                                if (_targetDate != null)
                                  IconButton(
                                    tooltip: 'Remove date',
                                    onPressed: () =>
                                        setState(() => _targetDate = null),
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 18),
                          TextFormField(
                            key: const Key('savingsStartField'),
                            controller: _startController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Already saved (optional)',
                              hintText: '0',
                              suffixText: '₮',
                            ),
                            validator: _validateStart,
                          ),
                        ],
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        style: const TextStyle(color: AppColors.coral),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton(
                      key: const Key('createSavingsButton'),
                      onPressed: _saving ? null : _submit,
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Create savings account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SavingsDetailPage extends StatefulWidget {
  const _SavingsDetailPage({
    required this.account,
    required this.averageMonthlyIncome,
    required this.onChanged,
  });

  final SavingsAccount account;
  final double averageMonthlyIncome;
  final Future<void> Function() onChanged;

  @override
  State<_SavingsDetailPage> createState() => _SavingsDetailPageState();
}

class _SavingsDetailPageState extends State<_SavingsDetailPage> {
  final _repository = SavingsRepository();
  late SavingsAccount _account = widget.account;
  bool _busy = false;

  Future<void> _record({required bool deposit}) async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => _AmountDialog(
        title: deposit ? 'Add money' : 'Withdraw',
        maximum: deposit ? null : _account.balance,
      ),
    );
    if (amount == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await _repository.addEntry(
        accountId: _account.id,
        amount: deposit ? amount : -amount,
        note: deposit ? 'Deposit' : 'Withdrawal',
      );
      final updated = await _repository.loadAccount(_account.id);
      if (!mounted) return;
      setState(() => _account = updated);
      unawaited(widget.onChanged());
    } catch (error, stack) {
      debugPrint('savings entry failed: $error\n$stack');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is PostgrestException
                ? error.message
                : 'Could not save that. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete savings account?'),
        content: Text(
          '“${_account.name}” and its history will be deleted. '
          'This can’t be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.coral),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await _repository.deleteAccount(_account.id);
      unawaited(widget.onChanged());
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error, stack) {
      debugPrint('delete savings failed: $error\n$stack');
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = _account;
    final now = DateTime.now();
    final currency = account.currency;
    final income = widget.averageMonthlyIncome;
    final (goalLine, progressLine) = _savingsSummary(
      account,
      averageMonthlyIncome: income,
      now: now,
    );
    final progress = account.progress(averageMonthlyIncome: income, now: now);
    final target = account.goalTarget(averageMonthlyIncome: income);
    final needed = account.neededPerMonth(now);
    return Scaffold(
      appBar: AppBar(
        title: Text(account.name),
        backgroundColor: AppColors.canvas,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Delete savings account',
            onPressed: _busy ? null : _delete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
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
                            color: AppColors.mint,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: const Icon(
                            Icons.savings_outlined,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _signedMoney(account.balance, currency),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          goalLine,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .75),
                          ),
                        ),
                        if (progress != null) ...[
                          const SizedBox(height: 18),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 8,
                              color: const Color(0xFFB8F0D8),
                              backgroundColor: Colors.white.withValues(
                                alpha: .14,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          progressLine,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .75),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('addSavingsButton'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 50),
                          ),
                          onPressed: _busy
                              ? null
                              : () => _record(deposit: true),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add money'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('withdrawSavingsButton'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _busy || account.balance <= 0
                              ? null
                              : () => _record(deposit: false),
                          icon: const Icon(Icons.remove_rounded),
                          label: const Text('Withdraw'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _CardShell(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DetailRow(label: 'Goal', value: goalLine),
                        if (account.isPercentGoal)
                          _DetailRow(
                            label: 'This month’s target',
                            value: target == null
                                ? 'Waiting for income data'
                                : formatMoney(target, currency: currency),
                          ),
                        _DetailRow(
                          label: 'Saved this month',
                          value: _signedMoney(
                            account.savedInMonth(now),
                            currency,
                          ),
                        ),
                        if (needed != null)
                          _DetailRow(
                            label: 'Needed per month to hit the date',
                            value: formatMoney(needed, currency: currency),
                          ),
                        _DetailRow(
                          label: 'Created',
                          value: _formatDate(account.createdAt),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _CardShell(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'History',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        if (account.entries.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'Nothing added yet. Tap Add money to start.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.muted),
                            ),
                          )
                        else
                          for (final entry in account.entries)
                            _SavingsEntryRow(entry: entry, currency: currency),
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

class _SavingsEntryRow extends StatelessWidget {
  const _SavingsEntryRow({required this.entry, required this.currency});

  final SavingsEntry entry;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final deposit = entry.isDeposit;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Icon(
            deposit ? Icons.south_west_rounded : Icons.north_east_rounded,
            color: deposit ? AppColors.primary : AppColors.coral,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.note ?? (deposit ? 'Deposit' : 'Withdrawal'),
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatDateTime(entry.createdAt),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            formatMoney(
              entry.amount,
              currency: currency,
              sign: deposit ? '+' : '-',
            ),
            style: TextStyle(
              color: deposit ? AppColors.primary : AppColors.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({required this.title, this.maximum});

  final String title;
  final double? maximum;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = _parseAmount(_controller.text);
    final maximum = widget.maximum;
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter an amount above 0');
    } else if (maximum != null && amount > maximum + 0.001) {
      setState(
        () => _error = 'You only have ${formatMoney(maximum)} in this account',
      );
    } else {
      Navigator.of(context).pop(amount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maximum = widget.maximum;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const Key('savingsAmountField'),
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: 'Amount',
          suffixText: '₮',
          errorText: _error,
          helperText: maximum == null
              ? null
              : 'Up to ${formatMoney(maximum)}',
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
