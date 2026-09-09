import 'dart:async';

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:authenticator/features/authenticator/data/authenticator-repository.dart';
import 'package:authenticator/features/authenticator/presentation/authenticator_empty_state_screen.dart';
import 'package:authenticator/features/authenticator/presentation/totp-second-ticker.dart';
import 'package:authenticator/features/passwords/data/password-repository.dart';
import 'package:authenticator/features/passwords/presentation/passwords_placeholder_screen.dart';
import 'package:authenticator/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.themeMode,
    required this.onThemeModeChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode) onThemeModeChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final List<AuthenticatorAccountDraft> _accounts = [];
  final List<PasswordEntryDraft> _passwordEntries = [];
  final TotpSecondTicker _totpTicker = TotpSecondTicker();
  final AuthenticatorRepository _repository = LocalAuthenticatorRepository();
  final PasswordRepository _passwordRepository = LocalPasswordRepository();
  bool _isLoadingAccounts = true;
  bool _isLoadingPasswords = true;
  Future<void> _saveQueue = Future<void>.value();
  Future<void> _passwordSaveQueue = Future<void>.value();

  static const _items = [
    _HomeNavItem(
      label: 'Accounts',
      icon: Icons.key_rounded,
      selectedIcon: Icons.key,
    ),
    _HomeNavItem(
      label: 'Passwords',
      icon: Icons.lock_outline_rounded,
      selectedIcon: Icons.lock,
    ),
    _HomeNavItem(
      label: 'Settings',
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
    ),
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_loadAccounts());
    unawaited(_loadPasswordEntries());
  }

  @override
  void dispose() {
    _totpTicker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final screens = [
      _isLoadingAccounts
          ? const _AccountsLoadingView()
          : AuthenticatorEmptyStateScreen(
              accounts: _accounts,
              ticker: _totpTicker,
              onAccountAdded: _addAccount,
              onAccountUpdated: _updateAccount,
              onAccountDeleted: _deleteAccount,
              onAccountsReordered: _reorderAccounts,
            ),
      _isLoadingPasswords
          ? const _AccountsLoadingView()
          : PasswordsPlaceholderScreen(
              entries: _passwordEntries,
              onEntryAdded: _addPasswordEntry,
              onEntryUpdated: _updatePasswordEntry,
              onEntryDeleted: _deletePasswordEntry,
            ),
      SettingsScreen(
        themeMode: widget.themeMode,
        onThemeModeChanged: widget.onThemeModeChanged,
        accountCount: _accounts.length,
        passwordEntryCount: _passwordEntries.length,
        onVaultRestored: _refreshVaultData,
      ),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false, // bottom handled manually by nav bar insets
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomInset + 96),
                child: IndexedStack(index: _selectedIndex, children: screens),
              ),
            ),
            Positioned(
              left: AppSpacing.normal,
              right: AppSpacing.normal,
              bottom: bottomInset + AppSpacing.normal,
              child: _FloatingHomeNavBar(
                selectedIndex: _selectedIndex,
                items: _items,
                onSelected: (index) => setState(() => _selectedIndex = index),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addAccount(AuthenticatorAccountDraft account) {
    if (_hasDuplicateAccount(account)) {
      _showAccountsMessage('Account already exists.');
      return;
    }

    setState(() {
      _selectedIndex = 0;
      _accounts.insert(0, account);
    });
    _schedulePersist();
  }

  void _updateAccount(
    AuthenticatorAccountDraft current,
    AuthenticatorAccountDraft updated,
  ) {
    final index = _accounts.indexOf(current);
    if (index < 0) return;
    if (_hasDuplicateAccount(updated, excludedAccount: current)) {
      _showAccountsMessage('Account already exists.');
      return;
    }

    setState(() => _accounts[index] = updated);
    _schedulePersist();
  }

  void _deleteAccount(AuthenticatorAccountDraft account) {
    setState(() => _accounts.remove(account));
    _schedulePersist();
  }

  void _reorderAccounts(List<AuthenticatorAccountDraft> reorderedAccounts) {
    setState(() {
      _accounts
        ..clear()
        ..addAll(reorderedAccounts);
    });
    _schedulePersist();
  }

  void _addPasswordEntry(PasswordEntryDraft entry) {
    setState(() {
      _selectedIndex = 1;
      _passwordEntries.insert(0, entry);
    });
    _schedulePasswordPersist();
  }

  void _updatePasswordEntry(
    PasswordEntryDraft current,
    PasswordEntryDraft updated,
  ) {
    final index = _indexOfPasswordEntry(current);
    if (index < 0) return;

    setState(() => _passwordEntries[index] = updated);
    _schedulePasswordPersist();
  }

  void _deletePasswordEntry(PasswordEntryDraft entry) {
    final index = _indexOfPasswordEntry(entry);
    if (index < 0) return;

    setState(() => _passwordEntries.removeAt(index));
    _schedulePasswordPersist();
  }

  int _indexOfPasswordEntry(PasswordEntryDraft entry) {
    final id = entry.id;
    if (id != null) {
      final index = _passwordEntries.indexWhere(
        (candidate) => candidate.id == id,
      );
      if (index >= 0) return index;
    }

    return _passwordEntries.indexOf(entry);
  }

  bool _hasDuplicateAccount(
    AuthenticatorAccountDraft candidate, {
    AuthenticatorAccountDraft? excludedAccount,
  }) {
    final candidateKey = _accountIdentityKey(candidate);

    for (final account in _accounts) {
      if (identical(account, excludedAccount)) {
        continue;
      }
      if (excludedAccount?.id != null && account.id == excludedAccount!.id) {
        continue;
      }
      if (_accountIdentityKey(account) == candidateKey) {
        return true;
      }
    }

    return false;
  }

  String _accountIdentityKey(AuthenticatorAccountDraft account) {
    return [
      account.issuer.trim().toLowerCase(),
      account.accountName.trim().toLowerCase(),
      account.normalizedSecret,
      account.algorithm.label,
      account.digits,
      account.period,
    ].join('|');
  }

  void _showAccountsMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _loadAccounts() async {
    try {
      final accounts = await _repository.getAccounts();
      if (!mounted) return;

      setState(() {
        _accounts
          ..clear()
          ..addAll(accounts);
        _isLoadingAccounts = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingAccounts = false);
    }
  }

  Future<void> _loadPasswordEntries() async {
    try {
      final entries = await _passwordRepository.getEntries();
      if (!mounted) return;

      setState(() {
        _passwordEntries
          ..clear()
          ..addAll(entries);
        _isLoadingPasswords = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingPasswords = false);
    }
  }

  Future<void> _refreshVaultData() async {
    if (!mounted) return;

    setState(() {
      _isLoadingAccounts = true;
      _isLoadingPasswords = true;
    });
    await Future.wait([_loadAccounts(), _loadPasswordEntries()]);
  }

  void _schedulePersist() {
    _saveQueue = _saveQueue.then((_) async {
      try {
        await _persistAccounts(List<AuthenticatorAccountDraft>.from(_accounts));
      } catch (_) {}
    });
  }

  void _schedulePasswordPersist() {
    _passwordSaveQueue = _passwordSaveQueue.then((_) async {
      try {
        await _persistPasswordEntries(
          List<PasswordEntryDraft>.from(_passwordEntries),
        );
      } catch (_) {}
    });
  }

  Future<void> _persistAccounts(
    List<AuthenticatorAccountDraft> accounts,
  ) async {
    final persistedAccounts = await _repository.saveAccounts(accounts);
    if (!mounted) return;

    setState(() {
      _accounts
        ..clear()
        ..addAll(persistedAccounts);
    });
  }

  Future<void> _persistPasswordEntries(List<PasswordEntryDraft> entries) async {
    final persistedEntries = await _passwordRepository.saveEntries(entries);
    if (!mounted) return;

    setState(() {
      _passwordEntries
        ..clear()
        ..addAll(persistedEntries);
    });
  }
}

class _AccountsLoadingView extends StatelessWidget {
  const _AccountsLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator.adaptive());
  }
}

class _FloatingHomeNavBar extends StatelessWidget {
  const _FloatingHomeNavBar({
    required this.selectedIndex,
    required this.items,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<_HomeNavItem> items;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(36),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            for (var index = 0; index < items.length; index++)
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    color: index == selectedIndex
                        ? context.appThemeColors.surfaceSoft
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.large),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.large),
                    onTap: () => onSelected(index),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.md,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            index == selectedIndex
                                ? items[index].selectedIcon
                                : items[index].icon,
                            size: 22,
                            color: index == selectedIndex
                                ? themeColors.textPrimary
                                : themeColors.inactive,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            items[index].label,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontSize: 12,
                                  color: index == selectedIndex
                                      ? themeColors.textPrimary
                                      : themeColors.inactive,
                                  fontWeight: index == selectedIndex
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HomeNavItem {
  const _HomeNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
