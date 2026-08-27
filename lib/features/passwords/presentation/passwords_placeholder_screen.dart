import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/widgets/app_primary_button.dart';
import 'package:authenticator/core/widgets/security_illustration.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:authenticator/features/passwords/presentation/password-entry-details-screen.dart';
import 'package:authenticator/features/passwords/presentation/password-entry-list-card.dart';
import 'package:authenticator/features/passwords/presentation/password-template-selection-screen.dart';
import 'package:flutter/material.dart';

class PasswordsPlaceholderScreen extends StatefulWidget {
  const PasswordsPlaceholderScreen({
    required this.entries,
    required this.onEntryAdded,
    required this.onEntryUpdated,
    required this.onEntryDeleted,
    super.key,
  });

  final List<PasswordEntryDraft> entries;
  final ValueChanged<PasswordEntryDraft> onEntryAdded;
  final void Function(PasswordEntryDraft current, PasswordEntryDraft updated)
  onEntryUpdated;
  final ValueChanged<PasswordEntryDraft> onEntryDeleted;

  @override
  State<PasswordsPlaceholderScreen> createState() =>
      _PasswordsPlaceholderScreenState();
}

class _PasswordsPlaceholderScreenState
    extends State<PasswordsPlaceholderScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredEntries = widget.entries.where(_matchesSearch).toList();
    final showSearch =
        widget.entries.length > 3 || _searchController.text.isNotEmpty;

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
                      'Passwords',
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                  ),
                  const _CloudSyncIndicator(),
                ],
              ),
              if (widget.entries.isEmpty)
                _PasswordEmptyState(onAdd: _openTemplateSelection)
              else ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Keep your passwords secure and easy to access.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (showSearch) ...[
                  const SizedBox(height: AppSpacing.xl),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: context.appThemeColors.surface,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                AppPrimaryButton(
                  label: 'Add new',
                  leadingIcon: Icons.add_rounded,
                  onPressed: _openTemplateSelection,
                ),
                const SizedBox(height: AppSpacing.xl),
                if (filteredEntries.isEmpty)
                  _NoPasswordSearchResults(onClear: _clearSearch)
                else
                  for (final entry in filteredEntries)
                    PasswordEntryListCard(
                      entry: entry,
                      onTap: () => _openEntryDetails(entry),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  bool _matchesSearch(PasswordEntryDraft entry) {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return true;

    return entry.serviceName.toLowerCase().contains(query) ||
        entry.username.toLowerCase().contains(query) ||
        entry.url.toLowerCase().contains(query);
  }

  Future<void> _openTemplateSelection() async {
    final draft = await Navigator.of(context).push<PasswordEntryDraft>(
      MaterialPageRoute(
        builder: (_) => const PasswordTemplateSelectionScreen(),
      ),
    );
    if (!mounted || draft == null) return;

    widget.onEntryAdded(draft);
  }

  Future<void> _openEntryDetails(PasswordEntryDraft entry) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PasswordEntryDetailsScreen(
          entry: entry,
          onEntryUpdated: widget.onEntryUpdated,
          onEntryDeleted: widget.onEntryDeleted,
        ),
      ),
    );
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
  }
}

class _PasswordEmptyState extends StatelessWidget {
  const _PasswordEmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 48),
        const Center(
          child: SecurityIllustration(
            size: 260,
            variant: SecurityIllustrationVariant.password,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: Text(
            'Save passwords',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: SizedBox(
            width: 300,
            child: Text(
              'Keep your accounts secure and easy to access.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        AppPrimaryButton(
          label: 'Add new',
          leadingIcon: Icons.add_rounded,
          onPressed: onAdd,
        ),
      ],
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

class _NoPasswordSearchResults extends StatelessWidget {
  const _NoPasswordSearchResults({required this.onClear});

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
            'No matching passwords.',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Try a different service, username, or URL.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(onPressed: onClear, child: const Text('Clear search')),
        ],
      ),
    );
  }
}
