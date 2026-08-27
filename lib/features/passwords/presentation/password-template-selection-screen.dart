import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:authenticator/features/passwords/presentation/password-entry-form-screen.dart';
import 'package:flutter/material.dart';

class PasswordTemplateSelectionScreen extends StatefulWidget {
  const PasswordTemplateSelectionScreen({super.key});

  @override
  State<PasswordTemplateSelectionScreen> createState() =>
      _PasswordTemplateSelectionScreenState();
}

class _PasswordTemplateSelectionScreenState
    extends State<PasswordTemplateSelectionScreen> {
  final _searchController = TextEditingController();

  static const _templates = [
    _PasswordTemplate('1Password Login', 'https://1password.com'),
    _PasswordTemplate('Activision Login', 'https://activision.com'),
    _PasswordTemplate('Airbnb Login', 'https://airbnb.com'),
    _PasswordTemplate('Airtable Login', 'https://airtable.com'),
    _PasswordTemplate('Akamai Login', 'https://akamai.com'),
    _PasswordTemplate('American Airlines Login', 'https://aa.com'),
    _PasswordTemplate('American Express Login', 'https://americanexpress.com'),
    _PasswordTemplate('Android Studio Login', 'https://developer.android.com'),
    _PasswordTemplate('Angular Login', 'https://angular.dev'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final templates = _templates.where((template) {
      return template.title.toLowerCase().contains(query) ||
          template.url.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        centerTitle: true,
        title: const Text('Add password'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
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
                  const SizedBox(height: AppSpacing.xl),
                  _AddPasswordTemplateCard(onTap: _openCustomForm),
                  const SizedBox(height: AppSpacing.xl),
                  Expanded(
                    child: ListView.separated(
                      itemCount: templates.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final template = templates[index];
                        return _PasswordTemplateCard(
                          template: template,
                          onTap: () => _openTemplateForm(template),
                        );
                      },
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

  Future<void> _openCustomForm() async {
    final draft = await Navigator.of(context).push<PasswordEntryDraft>(
      MaterialPageRoute(builder: (_) => const PasswordEntryFormScreen()),
    );
    _handleDraftSaved(draft);
  }

  Future<void> _openTemplateForm(_PasswordTemplate template) async {
    final draft = await Navigator.of(context).push<PasswordEntryDraft>(
      MaterialPageRoute(
        builder: (_) => PasswordEntryFormScreen(
          initialServiceName: template.title.replaceFirst(' Login', ''),
          initialUrl: template.url,
        ),
      ),
    );
    _handleDraftSaved(draft);
  }

  void _handleDraftSaved(PasswordEntryDraft? draft) {
    if (!mounted || draft == null) return;
    Navigator.of(context).pop(draft);
  }
}

class _AddPasswordTemplateCard extends StatelessWidget {
  const _AddPasswordTemplateCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: context.appThemeColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.bluePrimary.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.add_rounded, color: AppColors.bluePrimary),
            SizedBox(width: 12),
            Text('Add new'),
          ],
        ),
      ),
    );
  }
}

class _PasswordTemplateCard extends StatelessWidget {
  const _PasswordTemplateCard({required this.template, required this.onTap});

  final _PasswordTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: themeColors.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: themeColors.surfaceSoft,
              foregroundColor: themeColors.textPrimary,
              child: Text(template.title.characters.first),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    template.url,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: themeColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _PasswordTemplate {
  const _PasswordTemplate(this.title, this.url);

  final String title;
  final String url;
}
