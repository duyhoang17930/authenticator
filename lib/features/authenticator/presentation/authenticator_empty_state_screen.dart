import 'dart:math';

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/widgets/app_primary_button.dart';
import 'package:authenticator/core/widgets/security_illustration.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/features/authenticator/presentation/manual-authenticator-entry-screen.dart';
import 'package:authenticator/features/authenticator/presentation/widgets/authenticator-account-card.dart';
import 'package:flutter/material.dart';

class AuthenticatorEmptyStateScreen extends StatelessWidget {
  const AuthenticatorEmptyStateScreen({
    required this.accounts,
    required this.onAccountAdded,
    super.key,
  });

  final List<AuthenticatorAccountDraft> accounts;
  final ValueChanged<AuthenticatorAccountDraft> onAccountAdded;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: accounts.isEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Authenticator',
                            style: Theme.of(context).textTheme.displayLarge,
                          ),
                        ),
                        const _CloudSyncIndicator(),
                      ],
                    ),
                    const SizedBox(height: 72),
                    Center(
                      child: SecurityIllustration(
                        size: min(screenWidth * 0.78, 320),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'Add your first\naccount',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: 320,
                      child: Text(
                        'Protect your accounts with two-step verification.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: 40),
                    AppPrimaryButton(
                      label: 'Add new',
                      leadingIcon: Icons.add_rounded,
                      onPressed: () => _showAddAccountSheet(context),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Authenticator',
                            style: Theme.of(context).textTheme.displayLarge,
                          ),
                        ),
                        const _CloudSyncIndicator(),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Your verification codes refresh automatically.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: 'Add new',
                      leadingIcon: Icons.add_rounded,
                      onPressed: () => _showAddAccountSheet(context),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    for (final account in accounts)
                      AuthenticatorAccountCard(account: account),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _showAddAccountSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.separator,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetOption(
                    label: 'Scan QR code',
                    icon: Icons.qr_code_scanner_rounded,
                    onTap: () => _announceDeferredFeature(
                      context,
                      sheetContext,
                      'QR scanning',
                    ),
                  ),
                  _SheetOption(
                    label: 'Enter setup key',
                    icon: Icons.keyboard_alt_outlined,
                    onTap: () {
                      _openManualSetup(context, sheetContext);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openManualSetup(
    BuildContext context,
    BuildContext sheetContext,
  ) async {
    Navigator.of(sheetContext).pop();

    final draft = await Navigator.of(context).push<AuthenticatorAccountDraft>(
      MaterialPageRoute(builder: (_) => const ManualAuthenticatorEntryScreen()),
    );
    if (draft != null) {
      onAccountAdded(draft);
    }
  }

  void _announceDeferredFeature(
    BuildContext context,
    BuildContext sheetContext,
    String feature,
  ) {
    Navigator.of(sheetContext).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature comes in the next slice.')),
    );
  }
}

class _CloudSyncIndicator extends StatelessWidget {
  const _CloudSyncIndicator();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.cloud_upload_outlined,
            color: AppColors.textSecondary,
            size: 22,
          ),
        ),
        const Positioned(
          top: 8,
          right: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.red,
              shape: BoxShape.circle,
            ),
            child: SizedBox(width: 8, height: 8),
          ),
        ),
      ],
    );
  }
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.textPrimary),
      title: Text(label, style: Theme.of(context).textTheme.titleLarge),
      onTap: onTap,
    );
  }
}
