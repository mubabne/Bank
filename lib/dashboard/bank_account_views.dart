part of '../dashboard_page.dart';

class _BankAccountsSection extends StatelessWidget {
  const _BankAccountsSection({
    required this.snapshot,
    required this.syncing,
    required this.onChanged,
  });

  final DashboardSnapshot snapshot;
  final bool syncing;
  final Future<void> Function() onChanged;

  Future<void> _openEditor(
    BuildContext context, [
    BankAccountConfig? account,
  ]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _BankAccountEditor(
          existing: account,
          accounts: snapshot.bankAccounts,
        ),
      ),
    );
    if (saved == true && context.mounted) await onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final accounts = snapshot.bankAccounts;
    final unavailable =
        snapshot.bankAccountsSetupNeeded || snapshot.bankAccountsLoadFailed;
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.bankAccounts,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (!unavailable)
                TextButton.icon(
                  onPressed: syncing ? null : () => _openEditor(context),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(s.addBankAccount),
                ),
            ],
          ),
          if (unavailable) ...[
            const SizedBox(height: 8),
            Text(
              snapshot.bankAccountsSetupNeeded
                  ? s.bankAccountsSetupNeeded
                  : s.loadFailed,
            ),
            TextButton(onPressed: onChanged, child: Text(s.tryAgain)),
          ] else if (accounts.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              s.bankAccountsEmpty,
              style: const TextStyle(color: AppColors.muted),
            ),
          ] else
            for (final account in accounts) ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(
                    Icons.account_balance_outlined,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          account.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          [
                            s.bankName(account.bank),
                            if (account.accountSuffix case final suffix?)
                              '•••• $suffix',
                          ].join(' · '),
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        Text(
                          account.sender,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        Text(
                          account.syncEnabled
                              ? account.currentBalance == null
                                    ? s.noBankBalance
                                    : formatMoney(
                                        account.currentBalance!,
                                        sign: account.currentBalance! < 0
                                            ? '-'
                                            : '',
                                      )
                              : s.bankSyncPaused,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: s.editBankAccount,
                    onPressed: syncing
                        ? null
                        : () => _openEditor(context, account),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

class _BankAccountEditor extends StatefulWidget {
  const _BankAccountEditor({required this.existing, required this.accounts});

  final BankAccountConfig? existing;
  final List<BankAccountConfig> accounts;

  @override
  State<_BankAccountEditor> createState() => _BankAccountEditorState();
}

class _BankAccountEditorState extends State<_BankAccountEditor> {
  final _formKey = GlobalKey<FormState>();
  late BankPreset _bank = widget.existing?.bank ?? BankPreset.golomt;
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _sender = TextEditingController(
    text: widget.existing?.sender ?? _bank.defaultSender,
  );
  late final _suffix = TextEditingController(
    text: widget.existing?.accountSuffix,
  );
  late bool _syncEnabled = widget.existing?.syncEnabled ?? true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _sender.dispose();
    _suffix.dispose();
    super.dispose();
  }

  String? _validateSuffix(String? value, AppStrings s) {
    final suffix = value?.trim() ?? '';
    if (suffix.isNotEmpty && !RegExp(r'^[0-9]{4}$').hasMatch(suffix)) {
      return s.enterBankSuffix;
    }
    final sender = _sender.text.trim().toLowerCase();
    final shared = widget.accounts.where(
      (account) =>
          account.id != widget.existing?.id && account.sender == sender,
    );
    if (shared.any((account) => account.accountSuffix == null)) {
      return s.updateExistingBankSuffix;
    }
    if (shared.isNotEmpty && suffix.isEmpty) {
      return s.sharedBankSenderNeedsSuffix;
    }
    if (shared.any((account) => account.accountSuffix == suffix)) {
      return s.duplicateBankAccount;
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final s = AppStrings.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final suffix = _suffix.text.trim();
      await BankAccountRepository().saveAccount(
        existing: widget.existing,
        name: _name.text.trim(),
        bank: _bank,
        sender: _sender.text.trim().toLowerCase(),
        accountSuffix: suffix.isEmpty ? null : suffix,
        syncEnabled: _syncEnabled,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is PostgrestException && error.code == '23505'
            ? s.duplicateBankAccount
            : s.couldNotSave;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? s.addBankAccount : s.editBankAccount,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: _CardShell(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<BankPreset>(
                        initialValue: _bank,
                        decoration: InputDecoration(labelText: s.bank),
                        items: [
                          for (final bank in BankPreset.values)
                            DropdownMenuItem(
                              value: bank,
                              child: Text(s.bankName(bank)),
                            ),
                        ],
                        onChanged: _saving
                            ? null
                            : (bank) {
                                if (bank == null || bank == _bank) return;
                                setState(() {
                                  _bank = bank;
                                  _sender.text = bank.defaultSender ?? '';
                                });
                              },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _bank == BankPreset.golomt
                            ? s.golomtSetupHelp
                            : s.otherBankSetupHelp,
                      ),
                      const SizedBox(height: 18),
                      TextFormField(
                        enabled: !_saving,
                        controller: _name,
                        decoration: InputDecoration(
                          labelText: s.bankAccountNickname,
                          hintText: s.bankAccountNicknameHint,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        maxLength: 60,
                        validator: (value) {
                          final name = value?.trim() ?? '';
                          if (name.isEmpty) return s.giveItAName;
                          return name == BankAccountConfig.legacy.name
                              ? s.duplicateBankAccount
                              : null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        enabled: !_saving,
                        controller: _sender,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        decoration: InputDecoration(labelText: s.alertSender),
                        validator: (value) {
                          final address = value?.trim().toLowerCase() ?? '';
                          return address.length <= 254 &&
                                  BankAccountConfig.addressPattern.hasMatch(
                                    address,
                                  )
                              ? null
                              : s.enterAlertSender;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        enabled: !_saving,
                        controller: _suffix,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: s.bankAccountSuffix,
                          helperText: s.bankAccountSuffixHelp,
                          helperMaxLines: 3,
                          errorMaxLines: 3,
                        ),
                        validator: (value) => _validateSuffix(value, s),
                      ),
                      if (widget.existing != null) ...[
                        const SizedBox(height: 10),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(s.bankSyncEnabled),
                          value: _syncEnabled,
                          onChanged: _saving
                              ? null
                              : (value) => setState(() => _syncEnabled = value),
                        ),
                      ],
                      if (_error case final error?) ...[
                        const SizedBox(height: 12),
                        Text(
                          error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: _saving ? null : _save,
                        child: Text(_saving ? s.savingBankAccount : s.save),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
