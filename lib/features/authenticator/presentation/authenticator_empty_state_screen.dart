import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/widgets/app_primary_button.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/features/authenticator/presentation/manual-authenticator-entry-screen.dart';
import 'package:authenticator/features/authenticator/presentation/qr-authenticator-scan-screen.dart';
import 'package:authenticator/features/authenticator/presentation/totp-second-ticker.dart';
import 'package:authenticator/features/authenticator/presentation/widgets/add-authenticator-account-sheet.dart';
import 'package:authenticator/features/authenticator/presentation/widgets/authenticator-account-card.dart';
import 'package:authenticator/features/authenticator/presentation/widgets/authenticator-empty-placeholder.dart';
import 'package:authenticator/features/authenticator/presentation/widgets/authenticator-search-field.dart';
import 'package:flutter/material.dart';

class AuthenticatorEmptyStateScreen extends StatefulWidget {
  const AuthenticatorEmptyStateScreen({
    required this.accounts,
    required this.ticker,
    required this.onAccountAdded,
    required this.onAccountUpdated,
    required this.onAccountDeleted,
    required this.onAccountsReordered,
    super.key,
  });

  final List<AuthenticatorAccountDraft> accounts;
  final TotpSecondTicker ticker;
  final ValueChanged<AuthenticatorAccountDraft> onAccountAdded;
  final void Function(
    AuthenticatorAccountDraft current,
    AuthenticatorAccountDraft updated,
  )
  onAccountUpdated;
  final ValueChanged<AuthenticatorAccountDraft> onAccountDeleted;
  final ValueChanged<List<AuthenticatorAccountDraft>> onAccountsReordered;

  @override
  State<AuthenticatorEmptyStateScreen> createState() =>
      _AuthenticatorEmptyStateScreenState();
}

class _AuthenticatorEmptyStateScreenState
    extends State<AuthenticatorEmptyStateScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredAccounts = widget.accounts.where(_matchesSearch).toList();
    final showSearch =
        widget.accounts.length > 3 || _searchController.text.isNotEmpty;
    final canReorder =
        _searchController.text.trim().isEmpty && widget.accounts.length > 1;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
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
              if (widget.accounts.isEmpty)
                AuthenticatorEmptyPlaceholder(
                  onAddAccount: _showAddAccountSheet,
                )
              else ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Your verification codes refresh automatically.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (showSearch) ...[
                  const SizedBox(height: AppSpacing.xl),
                  AuthenticatorSearchField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                AppPrimaryButton(
                  label: 'Add new',
                  leadingIcon: Icons.add_rounded,
                  onPressed: _showAddAccountSheet,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (filteredAccounts.isEmpty)
                  _NoSearchResults(onClear: _clearSearch)
                else if (canReorder)
                  ReorderableListView.builder(
                    shrinkWrap: true,
                    buildDefaultDragHandles: false,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredAccounts.length,
                    onReorder: _reorderAccounts,
                    itemBuilder: (context, index) {
                      final account = filteredAccounts[index];
                      return AuthenticatorAccountCard(
                        key: ValueKey(account.id ?? account.normalizedSecret),
                        account: account,
                        ticker: widget.ticker,
                        onEdit: () => _openManualSetup(initialDraft: account),
                        onDelete: () => _confirmDelete(account),
                        reorderHandle: ReorderableDragStartListener(
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              Icons.drag_handle_rounded,
                              color: context.appThemeColors.textSecondary,
                            ),
                          ),
                        ),
                      );
                    },
                  )
                else
                  for (final account in filteredAccounts)
                    AuthenticatorAccountCard(
                      account: account,
                      ticker: widget.ticker,
                      onEdit: () => _openManualSetup(initialDraft: account),
                      onDelete: () => _confirmDelete(account),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool _matchesSearch(AuthenticatorAccountDraft account) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return true;

    return account.issuer.toLowerCase().contains(query) ||
        account.accountName.toLowerCase().contains(query);
  }

  Future<void> _showAddAccountSheet() {
    return showAddAuthenticatorAccountSheet(
      context,
      onScanQrCode: _openQrScanner,
      onManualSetup: _openManualSetup,
    );
  }

  Future<void> _openQrScanner() async {
    final savedDraft = await Navigator.of(context)
        .push<AuthenticatorAccountDraft>(
          MaterialPageRoute(builder: (_) => const QrAuthenticatorScanScreen()),
        );
    if (!mounted || savedDraft == null) return;

    widget.onAccountAdded(savedDraft);
  }

  Future<void> _openManualSetup({
    AuthenticatorAccountDraft? initialDraft,
  }) async {
    final savedDraft = await Navigator.of(context)
        .push<AuthenticatorAccountDraft>(
          MaterialPageRoute(
            builder: (_) =>
                ManualAuthenticatorEntryScreen(initialDraft: initialDraft),
          ),
        );
    if (!mounted || savedDraft == null) return;

    if (initialDraft == null) {
      widget.onAccountAdded(savedDraft);
      return;
    }

    widget.onAccountUpdated(initialDraft, savedDraft);
  }

  Future<void> _confirmDelete(AuthenticatorAccountDraft account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete ${account.issuer}?'),
          content: const Text('This account will be removed from the list.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      widget.onAccountDeleted(account);
    }
  }

  void _reorderAccounts(int oldIndex, int newIndex) {
    final reordered = List<AuthenticatorAccountDraft>.from(widget.accounts);
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }

    final movedAccount = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, movedAccount);
    widget.onAccountsReordered(reordered);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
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
          decoration: BoxDecoration(
            color: context.appThemeColors.surface,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.cloud_upload_outlined,
            color: context.appThemeColors.textSecondary,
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

class _NoSearchResults extends StatelessWidget {
  const _NoSearchResults({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'No matching accounts.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Try a different issuer or account name.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(onPressed: onClear, child: const Text('Clear search')),
        ],
      ),
    );
  }
}
