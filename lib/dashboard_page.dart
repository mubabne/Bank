import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'bank_account.dart';
import 'bank_account_repository.dart';
import 'bank_transaction.dart';
import 'finance_insights.dart';
import 'gmail_service.dart';
import 'l10n/app_strings.dart';
import 'l10n/language_controller.dart';
import 'l10n/language_switcher.dart';
import 'login_page.dart';
import 'savings_account.dart';
import 'savings_repository.dart';
import 'theme.dart';
import 'transaction_repository.dart';

part 'dashboard/bank_account_views.dart';
part 'dashboard/category_pages.dart';
part 'dashboard/health_view.dart';
part 'dashboard/savings_views.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  static const routeName = '/dashboard';

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _repository = TransactionRepository();
  int _selectedIndex = 0;
  bool _balanceVisible = true;
  bool _syncing = false;
  bool _loading = true;
  String? _loadError;
  DashboardSnapshot? _snapshot;

  @override
  void initState() {
    super.initState();
    unawaited(_loadDashboard());
  }

  Future<void> _loadDashboard() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final snapshot = await _repository.loadDashboard();
      if (!mounted) return;
      setState(() => _snapshot = snapshot);
    } catch (error, stack) {
      debugPrint('loadDashboard failed: $error\n$stack');
      if (!mounted) return;
      setState(() => _loadError = _friendlyError(error, AppStrings.of(context)));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _syncInbox() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    try {
      final result = await _repository.syncGmail();
      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppStrings.of(context).enableBankSyncFirst)),
        );
        return;
      }
      final refreshed = await _repository.loadDashboard();
      if (!mounted) return;
      setState(() => _snapshot = refreshed);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppStrings.of(
              context,
            ).savedSync(result.transactions.length, result.messagesScanned),
          ),
        ),
      );
    } catch (error, stack) {
      debugPrint('Gmail sync failed: $error\n$stack');
      if (!mounted) return;
      final s = AppStrings.of(context);
      final message = GmailService.isRateLimitError(error)
          ? s.gmailRateLimited
          : s.gmailSyncFailed('$error');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _logout() async {
    await Future.wait([
      GmailService.instance.disconnect(),
      Supabase.instance.client.auth.signOut(),
    ]);
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(LoginPage.routeName, (_) => false);
  }

  static String _friendlyError(Object error, AppStrings s) {
    if (error is PostgrestException) return error.message;
    if (error is AuthException) return error.message;
    return s.loadFailed;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final desktop = constraints.maxWidth >= 980;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (desktop)
                  _DesktopRail(
                    selectedIndex: _selectedIndex,
                    onSelect: (index) => setState(() => _selectedIndex = index),
                    onLogout: () => unawaited(_logout()),
                  ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          desktop ? 38 : 20,
                          22,
                          desktop ? 38 : 20,
                          40,
                        ),
                        sliver: SliverList.list(
                          children: _buildContent(desktop),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 980
          ? NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.grid_view_rounded),
                  label: s.navOverview,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: s.navTransactions,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.pie_chart_outline_rounded),
                  label: s.navInsights,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.account_balance_outlined),
                  label: s.navAccounts,
                ),
              ],
            )
          : null,
    );
  }

  List<Widget> _buildContent(bool desktop) {
    final s = AppStrings.of(context);
    final header = _DashboardHeader(
      syncing: _syncing,
      onSync: _syncInbox,
      onLogout: () => unawaited(_logout()),
      greetingName:
          Supabase
              .instance
              .client
              .auth
              .currentUser
              ?.userMetadata?['display_name']
              ?.toString()
              .trim()
              .split(' ')
              .first,
      gmailEmail: GmailService.instance.account?.email,
    );

    if (_loading && _snapshot == null) {
      return [header, const SizedBox(height: 28), const _DashboardLoading()];
    }
    if (_loadError != null && _snapshot == null) {
      return [
        header,
        const SizedBox(height: 28),
        _DashboardError(message: _loadError!, onRetry: _loadDashboard),
      ];
    }

    final snapshot = _snapshot!;
    return switch (_selectedIndex) {
      1 => [
        _PageHeading(
          title: s.navTransactions,
          subtitle: s.transactionsSubtitle,
          action: _syncing ? null : _syncInbox,
        ),
        const SizedBox(height: 24),
        _TransactionsPage(transactions: snapshot.transactions),
      ],
      2 => [
        _PageHeading(title: s.navInsights, subtitle: s.insightsSubtitle),
        const SizedBox(height: 24),
        _InsightsPage(snapshot: snapshot),
      ],
      3 => [
        _PageHeading(title: s.navAccounts, subtitle: s.accountsSubtitle),
        const SizedBox(height: 24),
        _AccountsPage(
          snapshot: snapshot,
          onSync: _syncing ? null : _syncInbox,
          syncing: _syncing,
          onSavingsChanged: _loadDashboard,
        ),
      ],
      _ => [
        header,
        const SizedBox(height: 28),
        _DashboardGrid(
          desktop: desktop,
          balanceVisible: _balanceVisible,
          snapshot: snapshot,
          onToggleBalance: () =>
              setState(() => _balanceVisible = !_balanceVisible),
        ),
        const SizedBox(height: 18),
        _HealthCard(
          health: snapshot.insights.health,
          currency: snapshot.balanceCurrency,
        ),
        const SizedBox(height: 24),
        _ActivityLayout(desktop: desktop, snapshot: snapshot),
      ],
    };
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({
    required this.title,
    required this.subtitle,
    this.action,
  });

  final String title;
  final String subtitle;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 5),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
        if (action != null)
          OutlinedButton.icon(
            onPressed: action,
            icon: const Icon(Icons.sync_rounded, size: 19),
            label: Text(AppStrings.of(context).syncInbox),
          ),
      ],
    );
  }
}

class _TransactionsPage extends StatefulWidget {
  const _TransactionsPage({required this.transactions});

  final List<BankTransaction> transactions;

  @override
  State<_TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<_TransactionsPage> {
  String _query = '';
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final query = _query.trim().toLowerCase();
    final filtered = widget.transactions.where((transaction) {
      final matchesQuery =
          query.isEmpty ||
          transaction.title.toLowerCase().contains(query) ||
          transaction.category.toLowerCase().contains(query) ||
          s.categoryName(transaction.category).toLowerCase().contains(query) ||
          (transaction.description?.toLowerCase().contains(query) ?? false);
      final matchesFilter = switch (_filter) {
        'Income' => transaction.isIncome,
        'Expenses' => !transaction.isIncome,
        _ => true,
      };
      return matchesQuery && matchesFilter;
    }).toList();

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 360,
                child: TextField(
                  key: const Key('transactionSearchField'),
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: s.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
              ),
              for (final filter in const ['All', 'Expenses', 'Income'])
                ChoiceChip(
                  label: Text(switch (filter) {
                    'Expenses' => s.filterExpenses,
                    'Income' => s.filterIncome,
                    _ => s.filterAll,
                  }),
                  selected: _filter == filter,
                  onSelected: (_) => setState(() => _filter = filter),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            s.transactionCount(filtered.length),
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 42),
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    color: AppColors.muted,
                    size: 34,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.noMatchingTransactions,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            )
          else
            ...filtered.indexed.map(
              (entry) => _TransactionRow(
                transaction: entry.$2,
                showDivider: entry.$1 != filtered.length - 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _InsightsPage extends StatelessWidget {
  const _InsightsPage({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final income = snapshot.monthIncome;
    final insights = snapshot.insights;
    final categories = insights.categories;
    final topCategory = insights.thisMonth.isEmpty
        ? null
        : insights.thisMonth.first;
    final net = income - snapshot.monthSpent;
    final s = AppStrings.of(context);

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            final cards = [
              _InsightMetric(
                label: s.monthlySpendingCaps,
                value: formatMoney(
                  snapshot.monthSpent,
                  currency: snapshot.balanceCurrency,
                ),
                icon: Icons.arrow_outward_rounded,
                color: AppColors.coral,
              ),
              _InsightMetric(
                label: s.monthlyIncomeCaps,
                value: formatMoney(income, currency: snapshot.balanceCurrency),
                icon: Icons.south_west_rounded,
                color: AppColors.primary,
              ),
              _InsightMetric(
                label: s.netCashFlowCaps,
                value: formatMoney(
                  net,
                  currency: snapshot.balanceCurrency,
                  sign: net >= 0 ? '+' : '-',
                ),
                icon: net >= 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: net >= 0 ? AppColors.primary : AppColors.coral,
              ),
            ];
            if (!wide) {
              return Column(
                children: cards
                    .map(
                      (card) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: card,
                      ),
                    )
                    .toList(),
              );
            }
            return Row(
              children:
                  cards
                      .expand(
                        (card) => [
                          Expanded(child: card),
                          const SizedBox(width: 14),
                        ],
                      )
                      .toList()
                    ..removeLast(),
            );
          },
        ),
        const SizedBox(height: 18),
        _HealthCard(
          health: insights.health,
          currency: snapshot.balanceCurrency,
        ),
        const SizedBox(height: 18),
        _CardShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.categories, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                topCategory == null
                    ? s.categoriesEmptyHint
                    : s.largestCategory(s.categoryName(topCategory.name)),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 14),
              if (categories.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      s.noSpendingData,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ),
                )
              else
                for (final category in categories)
                  _CategoryRow(
                    category: category,
                    currency: snapshot.balanceCurrency,
                    averageDays: insights.health.daysOfData,
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InsightMetric extends StatelessWidget {
  const _InsightMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .7,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountsPage extends StatelessWidget {
  const _AccountsPage({
    required this.snapshot,
    required this.onSync,
    required this.syncing,
    required this.onSavingsChanged,
  });

  final DashboardSnapshot snapshot;
  final VoidCallback? onSync;
  final bool syncing;
  final Future<void> Function() onSavingsChanged;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final gmailEmail = GmailService.instance.account?.email;
    final userEmail = Supabase.instance.client.auth.currentUser?.email;
    return Column(
      children: [
        _BankAccountsSection(
          snapshot: snapshot,
          syncing: syncing,
          onChanged: onSavingsChanged,
        ),
        const SizedBox(height: 18),
        _CardShell(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 25,
                    backgroundColor: AppColors.mint,
                    child: Icon(
                      Icons.account_balance_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.gmailImports,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          gmailEmail ?? s.notConnected,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  _StatusPill(connected: gmailEmail != null),
                ],
              ),
              const Divider(height: 38),
              _AccountInfoRow(
                label: s.currentBalance,
                value: snapshot.currentBalance == null
                    ? s.notAvailable
                    : formatMoney(
                        snapshot.currentBalance!,
                        currency: snapshot.balanceCurrency,
                      ),
              ),
              _AccountInfoRow(
                label: s.transactionsImported,
                value: '${snapshot.transactions.length}',
              ),
              _AccountInfoRow(
                label: s.lastSynced,
                value: snapshot.lastSyncedAt == null
                    ? s.never
                    : _formatDateTime(snapshot.lastSyncedAt!),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.icon(
                  onPressed: onSync,
                  icon: const Icon(Icons.sync_rounded),
                  label: Text(
                    gmailEmail == null ? s.connectGmail : s.syncNow,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _SavingsSection(snapshot: snapshot, onChanged: onSavingsChanged),
        const SizedBox(height: 18),
        _CardShell(
          child: Row(
            children: [
              const Icon(
                Icons.person_outline_rounded,
                color: AppColors.primary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.mailanceProfile,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userEmail ?? s.signedIn,
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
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
              Row(
                children: [
                  const Icon(Icons.translate_rounded, color: AppColors.primary),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.languageTitle,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.languageSubtitle,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const LanguageSwitcher(),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.connected});
  final bool connected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: connected ? AppColors.mint : AppColors.line,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        connected
            ? AppStrings.of(context).connected
            : AppStrings.of(context).offline,
        style: TextStyle(
          color: connected ? AppColors.primaryDark : AppColors.muted,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopRail extends StatelessWidget {
  const _DesktopRail({
    required this.selectedIndex,
    required this.onSelect,
    required this.onLogout,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Container(
      width: 245,
      margin: const EdgeInsets.all(14),
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                _LogoBox(),
                SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Mailance',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 44),
          _RailItem(
            icon: Icons.grid_view_rounded,
            label: s.navOverview,
            selected: selectedIndex == 0,
            onTap: () => onSelect(0),
          ),
          _RailItem(
            icon: Icons.receipt_long_outlined,
            label: s.navTransactions,
            selected: selectedIndex == 1,
            onTap: () => onSelect(1),
          ),
          _RailItem(
            icon: Icons.pie_chart_outline_rounded,
            label: s.navInsights,
            selected: selectedIndex == 2,
            onTap: () => onSelect(2),
          ),
          _RailItem(
            icon: Icons.account_balance_outlined,
            label: s.navAccounts,
            selected: selectedIndex == 3,
            onTap: () => onSelect(3),
          ),
          const Spacer(),
          _RailItem(
            icon: Icons.logout_rounded,
            label: s.signOut,
            onTap: onLogout,
          ),
        ],
      ),
    );
  }
}

class _LogoBox extends StatelessWidget {
  const _LogoBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Image.asset(
        'assets/mailance_logo.png',
        filterQuality: FilterQuality.high,
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap ?? () {},
          borderRadius: BorderRadius.circular(13),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: selected ? Colors.white : Colors.white60,
                  size: 21,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.white70,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.syncing,
    required this.onSync,
    required this.onLogout,
    required this.greetingName,
    required this.gmailEmail,
  });

  final bool syncing;
  final VoidCallback onSync;
  final VoidCallback onLogout;
  final String? greetingName;
  final String? gmailEmail;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final name = greetingName;
    final initial = name == null || name.isEmpty
        ? 'M'
        : name.substring(0, 1).toUpperCase();
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.greeting(
                  name == null || name.isEmpty ? null : name,
                  DateTime.now().hour,
                ),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                gmailEmail ?? s.headerSubtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        if (MediaQuery.sizeOf(context).width > 570)
          OutlinedButton.icon(
            key: const Key('syncButton'),
            onPressed: syncing ? null : onSync,
            icon: syncing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded, size: 19),
            label: Text(syncing ? s.syncing : s.syncInbox),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.line),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
          )
        else
          IconButton.filledTonal(
            tooltip: s.connectAndSync,
            onPressed: syncing ? null : onSync,
            icon: syncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
          ),
        const SizedBox(width: 12),
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'logout') onLogout();
            if (value == 'language') {
              final controller = LanguageController.instance;
              unawaited(controller.select(controller.value.other));
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'profile', child: Text(s.profile)),
            PopupMenuItem(
              key: const Key('languageMenuItem'),
              value: 'language',
              child: Row(
                children: [
                  const Icon(Icons.translate_rounded, size: 20),
                  const SizedBox(width: 10),
                  Text(s.switchLanguageMenu),
                ],
              ),
            ),
            PopupMenuItem(value: 'logout', child: Text(s.signOut)),
          ],
          child: CircleAvatar(
            radius: 23,
            backgroundColor: AppColors.mint,
            child: Text(
              initial,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardGrid extends StatelessWidget {
  const _DashboardGrid({
    required this.desktop,
    required this.balanceVisible,
    required this.snapshot,
    required this.onToggleBalance,
  });

  final bool desktop;
  final bool balanceVisible;
  final DashboardSnapshot snapshot;
  final VoidCallback onToggleBalance;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _BalanceCard(
        balanceVisible: balanceVisible,
        balance: snapshot.currentBalance == null
            ? AppStrings.of(context).notAvailable
            : formatMoney(
                snapshot.currentBalance!,
                currency: snapshot.balanceCurrency,
              ),
        onToggle: onToggleBalance,
      ),
      _TodayCard(
        amount: formatMoney(
          snapshot.todaySpent,
          currency: snapshot.balanceCurrency,
          sign: snapshot.todaySpent == 0 ? '' : '-',
        ),
        transactionCount: snapshot.todayTransactionCount,
      ),
      _MonthCard(
        amount: formatMoney(
          snapshot.monthSpent,
          currency: snapshot.balanceCurrency,
        ),
        transactionCount: snapshot.monthTransactionCount,
      ),
      _IncomeCard(
        monthAmount: formatMoney(
          snapshot.monthIncome,
          currency: snapshot.balanceCurrency,
          sign: snapshot.monthIncome == 0 ? '' : '+',
        ),
        todayAmount: formatMoney(
          snapshot.todayIncome,
          currency: snapshot.balanceCurrency,
          sign: snapshot.todayIncome == 0 ? '' : '+',
        ),
        depositCount: snapshot.monthIncomeCount,
      ),
    ];

    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 10, child: cards[0]),
          const SizedBox(width: 16),
          Expanded(flex: 7, child: cards[1]),
          const SizedBox(width: 16),
          Expanded(flex: 7, child: cards[2]),
          const SizedBox(width: 16),
          Expanded(flex: 7, child: cards[3]),
        ],
      );
    }

    if (MediaQuery.sizeOf(context).width >= 610) {
      return Column(
        children: [
          cards[0],
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: cards[1]),
              const SizedBox(width: 14),
              Expanded(child: cards[2]),
              const SizedBox(width: 14),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(height: 14),
          cards[i],
        ],
      ],
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child, this.color = AppColors.surface});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color == AppColors.surface ? AppColors.line : color,
        ),
      ),
      child: child,
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({
    required this.balanceVisible,
    required this.balance,
    required this.onToggle,
  });

  final bool balanceVisible;
  final String balance;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return _CardShell(
      color: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                s.currentBalanceCaps,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: balanceVisible ? s.hideBalance : s.showBalance,
                onPressed: onToggle,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  balanceVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white70,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            balanceVisible ? balance : '••••••••',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: Color(0xFFB8F0D8),
                size: 19,
              ),
              const SizedBox(width: 7),
              Text(
                s.storedSecurely,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.68),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.amount, required this.transactionCount});

  final String amount;
  final int transactionCount;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardLabel(
            icon: Icons.today_outlined,
            label: AppStrings.of(context).todayCaps,
          ),
          const SizedBox(height: 20),
          Text(
            amount,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.of(context).acrossTransactions(transactionCount),
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          const _TinyProgress(value: 0.42, color: AppColors.coral),
        ],
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({required this.amount, required this.transactionCount});

  final String amount;
  final int transactionCount;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardLabel(
            icon: Icons.calendar_month_outlined,
            label: AppStrings.of(context).thisMonthCaps,
          ),
          const SizedBox(height: 20),
          Text(
            amount,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.of(context).recordedTransactions(transactionCount),
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          const _TinyProgress(value: 1, color: AppColors.primary),
        ],
      ),
    );
  }
}

class _IncomeCard extends StatelessWidget {
  const _IncomeCard({
    required this.monthAmount,
    required this.todayAmount,
    required this.depositCount,
  });

  final String monthAmount;
  final String todayAmount;
  final int depositCount;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardLabel(
            icon: Icons.south_west_rounded,
            label: AppStrings.of(context).incomeThisMonthCaps,
          ),
          const SizedBox(height: 20),
          Text(
            monthAmount,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.of(context).depositsLine(depositCount, todayAmount),
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _CardLabel extends StatelessWidget {
  const _CardLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.muted),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: .8,
          ),
        ),
      ],
    );
  }
}

class _TinyProgress extends StatelessWidget {
  const _TinyProgress({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 6,
        color: color,
        backgroundColor: AppColors.line,
      ),
    );
  }
}

class _ActivityLayout extends StatelessWidget {
  const _ActivityLayout({required this.desktop, required this.snapshot});

  final bool desktop;
  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    if (desktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 15,
            child: _TransactionsPanel(transactions: snapshot.transactions),
          ),
          const SizedBox(width: 18),
          Expanded(
            flex: 7,
            child: _SpendingPanel(
              insights: snapshot.insights,
              currency: snapshot.balanceCurrency,
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        _TransactionsPanel(transactions: snapshot.transactions),
        const SizedBox(height: 18),
        _SpendingPanel(
          insights: snapshot.insights,
          currency: snapshot.balanceCurrency,
        ),
      ],
    );
  }
}

class _TransactionsPanel extends StatelessWidget {
  const _TransactionsPanel({required this.transactions});

  final List<BankTransaction> transactions;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final displayedTransactions = transactions.take(8).toList();
    return _CardShell(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.recentTransactions,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Text(
                s.loadedCount(transactions.length),
                style: const TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (displayedTransactions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  const Icon(
                    Icons.mark_email_read_outlined,
                    color: AppColors.muted,
                    size: 32,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    s.noSavedTransactions,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ],
              ),
            )
          else
            ...displayedTransactions.indexed.map(
              (entry) => _TransactionRow(
                transaction: entry.$2,
                showDivider: entry.$1 != displayedTransactions.length - 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _TransactionVisual {
  const _TransactionVisual(this.icon, this.background, this.foreground);

  factory _TransactionVisual.forCategory(String category) {
    final (icon, background, foreground) = switch (category) {
      'Income' => (
        Icons.south_west_rounded,
        const Color(0xFFDDF3E8),
        AppColors.primary,
      ),
      'Dining' => (
        Icons.local_cafe_outlined,
        const Color(0xFFFFEEE0),
        const Color(0xFFA25B2C),
      ),
      'Groceries' => (
        Icons.shopping_basket_outlined,
        const Color(0xFFE6F2E9),
        const Color(0xFF2E7255),
      ),
      'Transport' => (
        Icons.directions_bus_outlined,
        const Color(0xFFE7EBF7),
        const Color(0xFF526A9B),
      ),
      'Bills' => (
        Icons.receipt_outlined,
        const Color(0xFFF3ECDD),
        const Color(0xFF8A6A2B),
      ),
      'Phone & internet' => (
        Icons.wifi_rounded,
        const Color(0xFFE3F0F5),
        const Color(0xFF2F6E86),
      ),
      'Shopping' => (
        Icons.shopping_bag_outlined,
        const Color(0xFFF5E6EF),
        const Color(0xFF9A4A78),
      ),
      'Health' => (
        Icons.local_pharmacy_outlined,
        const Color(0xFFFBE7E4),
        AppColors.coral,
      ),
      'Education' => (
        Icons.school_outlined,
        const Color(0xFFE9E6F5),
        const Color(0xFF5E52A0),
      ),
      'Entertainment' => (
        Icons.movie_outlined,
        const Color(0xFFF0E6F7),
        const Color(0xFF7D4FA6),
      ),
      'Subscriptions' => (
        Icons.autorenew_rounded,
        const Color(0xFFE6EEF7),
        const Color(0xFF46679A),
      ),
      'Loans' => (
        Icons.request_quote_outlined,
        const Color(0xFFF6E8E0),
        const Color(0xFF9B5A36),
      ),
      'Fees' => (
        Icons.percent_rounded,
        const Color(0xFFEDEDEA),
        const Color(0xFF6B6B66),
      ),
      'Cash' => (
        Icons.payments_outlined,
        const Color(0xFFE7F1E4),
        const Color(0xFF4F7A3E),
      ),
      'Transfers' => (
        Icons.swap_horiz_rounded,
        const Color(0xFFE7EBF7),
        const Color(0xFF526A9B),
      ),
      'Savings' => (
        Icons.savings_outlined,
        AppColors.mint,
        AppColors.primaryDark,
      ),
      'Own transfers' => (
        Icons.sync_alt_rounded,
        AppColors.mint,
        AppColors.primaryDark,
      ),
      'Invoices' => (
        Icons.description_outlined,
        const Color(0xFFF3ECDD),
        const Color(0xFF8A6A2B),
      ),
      'QPay payments' => (
        Icons.qr_code_2_rounded,
        const Color(0xFFE3F0F5),
        const Color(0xFF2F6E86),
      ),
      'SocialPay' => (
        Icons.phone_android_rounded,
        const Color(0xFFE6EEF7),
        const Color(0xFF46679A),
      ),
      _ => (
        Icons.account_balance_wallet_outlined,
        const Color(0xFFE9ECE8),
        AppColors.muted,
      ),
    };
    return _TransactionVisual(icon, background, foreground);
  }

  final IconData icon;
  final Color background;
  final Color foreground;
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction, required this.showDivider});

  final BankTransaction transaction;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final visual = _TransactionVisual.forCategory(transaction.category);
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showTransactionDetails(context, transaction),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: visual.background,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(visual.icon, color: visual.foreground, size: 21),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${AppStrings.of(context).categoryName(transaction.category)}'
                        '  •  ${_formatDateTime(transaction.date)}',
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
                  transaction.formattedAmount,
                  style: TextStyle(
                    color: transaction.isIncome
                        ? AppColors.primary
                        : AppColors.ink,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}

class _SpendingPanel extends StatelessWidget {
  const _SpendingPanel({required this.insights, required this.currency});

  final FinanceInsights insights;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final categories = insights.thisMonth.take(5).toList();
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.spendingThisMonth,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(
            s.totalAmount(
              formatMoney(insights.monthSpendingTotal, currency: currency),
            ),
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 14),
          if (categories.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                s.categoryTotalsAfterSync,
                style: const TextStyle(color: AppColors.muted),
              ),
            )
          else
            for (final category in categories)
              _CategoryRow(
                category: category,
                currency: currency,
                averageDays: insights.health.daysOfData,
              ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.categoriesInfo,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 12,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return const _CardShell(
      child: SizedBox(
        height: 220,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 36,
            color: AppColors.coral,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(AppStrings.of(context).tryAgain),
          ),
        ],
      ),
    );
  }
}

String _formatDateTime(DateTime value) {
  final local = value.toLocal();
  final date =
      '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  final time =
      '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  return '$date  $time';
}

void _showTransactionDetails(
  BuildContext context,
  BankTransaction transaction,
) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _TransactionDetailPage(transaction: transaction),
    ),
  );
}

class _TransactionDetailPage extends StatelessWidget {
  const _TransactionDetailPage({required this.transaction});

  final BankTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final visual = _TransactionVisual.forCategory(transaction.category);
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.transactionDetails),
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
                          transaction.formattedAmount,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          transaction.title,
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
                          label: s.merchantSubject,
                          value: transaction.title,
                        ),
                        _DetailRow(
                          label: s.category,
                          value: s.categoryName(transaction.category),
                        ),
                        _DetailRow(
                          label: s.dateAndTime,
                          value: _formatDateTime(transaction.date),
                        ),
                        _DetailRow(
                          label: s.currency,
                          value: transaction.currency,
                        ),
                        _DetailRow(
                          label: s.type,
                          value: transaction.isIncome ? s.income : s.expense,
                        ),
                        if (transaction.accountName case final name?)
                          _DetailRow(
                            label: s.bankAccount,
                            value: name == BankAccountConfig.legacy.name
                                ? s.gmailImports
                                : name,
                          ),
                        _DetailRow(
                          label: s.source,
                          value: transaction.source.toUpperCase(),
                        ),
                        if (transaction.description?.isNotEmpty ?? false)
                          _DetailRow(
                            label: s.description,
                            value: transaction.description!,
                          ),
                        if (transaction.emailSubject?.isNotEmpty ?? false)
                          _DetailRow(
                            label: s.emailSubject,
                            value: transaction.emailSubject!,
                          ),
                        if (transaction.emailSender?.isNotEmpty ?? false)
                          _DetailRow(
                            label: s.emailSender,
                            value: transaction.emailSender!,
                          ),
                        if (transaction.emailSnippet?.isNotEmpty ?? false)
                          _DetailRow(
                            label: s.emailPreview,
                            value: transaction.emailSnippet!,
                          ),
                        _DetailRow(
                          label: s.importReference,
                          value: transaction.gmailMessageId,
                          monospace: true,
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.monospace = false,
  });

  final String label;
  final String value;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: .8,
            ),
          ),
          const SizedBox(height: 5),
          SelectableText(
            value,
            style: TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
              fontFamily: monospace ? 'monospace' : null,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
        ],
      ),
    );
  }
}
