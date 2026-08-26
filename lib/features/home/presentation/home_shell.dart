import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/features/authenticator/presentation/authenticator_empty_state_screen.dart';
import 'package:authenticator/features/authenticator/presentation/totp-second-ticker.dart';
import 'package:authenticator/features/passwords/presentation/passwords_placeholder_screen.dart';
import 'package:authenticator/features/settings/presentation/settings_placeholder_screen.dart';
import 'package:flutter/material.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  final List<AuthenticatorAccountDraft> _accounts = [];
  final TotpSecondTicker _totpTicker = TotpSecondTicker();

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
  void dispose() {
    _totpTicker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final screens = [
      AuthenticatorEmptyStateScreen(
        accounts: _accounts,
        ticker: _totpTicker,
        onAccountAdded: _addAccount,
        onAccountUpdated: _updateAccount,
        onAccountDeleted: _deleteAccount,
      ),
      const PasswordsPlaceholderScreen(),
      const SettingsPlaceholderScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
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
    );
  }

  void _addAccount(AuthenticatorAccountDraft account) {
    setState(() {
      _selectedIndex = 0;
      _accounts.insert(0, account);
    });
  }

  void _updateAccount(
    AuthenticatorAccountDraft current,
    AuthenticatorAccountDraft updated,
  ) {
    final index = _accounts.indexOf(current);
    if (index < 0) return;

    setState(() => _accounts[index] = updated);
  }

  void _deleteAccount(AuthenticatorAccountDraft account) {
    setState(() => _accounts.remove(account));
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
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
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
                        ? AppColors.surfaceSoft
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
                                ? AppColors.textPrimary
                                : AppColors.inactive,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            items[index].label,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontSize: 12,
                                  color: index == selectedIndex
                                      ? AppColors.textPrimary
                                      : AppColors.inactive,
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
