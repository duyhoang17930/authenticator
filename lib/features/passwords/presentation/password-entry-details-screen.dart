import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/security/clipboard-security-service.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:authenticator/features/passwords/presentation/password-entry-form-screen.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class PasswordEntryDetailsScreen extends StatefulWidget {
  const PasswordEntryDetailsScreen({
    required this.entry,
    required this.onEntryUpdated,
    required this.onEntryDeleted,
    super.key,
  });

  final PasswordEntryDraft entry;
  final void Function(PasswordEntryDraft current, PasswordEntryDraft updated)
  onEntryUpdated;
  final ValueChanged<PasswordEntryDraft> onEntryDeleted;

  @override
  State<PasswordEntryDetailsScreen> createState() =>
      _PasswordEntryDetailsScreenState();
}

class _PasswordEntryDetailsScreenState
    extends State<PasswordEntryDetailsScreen> {
  final SettingsLocalStore _settingsStore = SettingsLocalStore();
  bool _isPasswordVisible = false;
  late PasswordEntryDraft _entry;

  @override
  void initState() {
    super.initState();
    _entry = widget.entry;
  }

  @override
  Widget build(BuildContext context) {
    final canOpenUrl = _launchUri != null;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: const Text('Password details'),
        actions: [
          IconButton(
            onPressed: _editEntry,
            icon: const Icon(Icons.edit_rounded),
          ),
          IconButton(
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeaderCard(entry: _entry),
                  const SizedBox(height: AppSpacing.xl),
                  _InfoCard(
                    title: 'Website',
                    value: _entry.url.isEmpty ? 'Not set' : _entry.url,
                    trailing: IconButton(
                      onPressed: canOpenUrl ? _openUrl : null,
                      icon: const Icon(
                        Icons.open_in_new_rounded,
                        color: AppColors.bluePrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _InfoCard(
                    title: 'Username',
                    value: _entry.username.isEmpty
                        ? 'Not set'
                        : _entry.username,
                    trailing: IconButton(
                      onPressed: _entry.username.isEmpty
                          ? null
                          : () async {
                              final timeout = await _settingsStore
                                  .getPasswordClipboardTimeout();
                              await _copyValue(
                                _entry.username,
                                'Username copied.',
                                slot: ClipboardClearSlot.password,
                                timeout: timeout,
                              );
                            },
                      icon: const Icon(
                        Icons.copy_rounded,
                        color: AppColors.bluePrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _InfoCard(
                    title: 'Password',
                    value: _isPasswordVisible
                        ? (_entry.password.isEmpty
                              ? 'Not set'
                              : _entry.password)
                        : _obscuredPassword,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: _entry.password.isEmpty
                              ? null
                              : () {
                                  setState(() {
                                    _isPasswordVisible = !_isPasswordVisible;
                                  });
                                },
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            color: AppColors.bluePrimary,
                          ),
                        ),
                        IconButton(
                          onPressed: _entry.password.isEmpty
                              ? null
                              : () async {
                                  final timeout = await _settingsStore
                                      .getPasswordClipboardTimeout();
                                  await _copyValue(
                                    _entry.password,
                                    'Password copied.',
                                    slot: ClipboardClearSlot.password,
                                    timeout: timeout,
                                  );
                                },
                          icon: const Icon(
                            Icons.copy_rounded,
                            color: AppColors.bluePrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _InfoCard(
                    title: 'Notes',
                    value: _entry.notes.isEmpty ? 'Not set' : _entry.notes,
                    isMultiline: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Uri? get _launchUri {
    final trimmed = _entry.url.trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme.isEmpty || uri.host.isEmpty) return null;
    return uri;
  }

  String get _obscuredPassword {
    if (_entry.password.isEmpty) return 'Not set';
    return '•' * _entry.password.length.clamp(8, 16);
  }

  Future<void> _copyValue(
    String value,
    String message, {
    required ClipboardClearSlot slot,
    required Duration timeout,
  }) async {
    await ClipboardSecurityService.instance.copyText(
      value,
      slot: slot,
      clearAfter: timeout,
    );
    await HapticFeedback.selectionClick();
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openUrl() async {
    final uri = _launchUri;
    if (uri == null) return;

    final didLaunch = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            didLaunch ? 'Opened website.' : 'Could not open website.',
          ),
        ),
      );
  }

  Future<void> _editEntry() async {
    final current = _entry;
    final updated = await Navigator.of(context).push<PasswordEntryDraft>(
      MaterialPageRoute(
        builder: (_) => PasswordEntryFormScreen(initialDraft: current),
      ),
    );
    if (!mounted || updated == null) return;

    widget.onEntryUpdated(current, updated);
    setState(() {
      _entry = updated;
      _isPasswordVisible = false;
    });
  }

  Future<void> _confirmDelete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete password?'),
          content: Text('Remove ${_entry.serviceName} from your vault?'),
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
    if (shouldDelete != true || !mounted) return;

    widget.onEntryDeleted(_entry);
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.entry});

  final PasswordEntryDraft entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: context.appThemeColors.surfaceSoft,
            foregroundColor: context.appThemeColors.textPrimary,
            child: Text(_monogram()),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.serviceName,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  entry.username.isEmpty ? 'Password entry' : entry.username,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _monogram() {
    if (entry.iconKey == 'microsoft') return 'MS';
    if (entry.iconKey == 'github') return 'GH';
    if (entry.iconKey == 'google') return 'G';
    return entry.serviceName.isEmpty ? '?' : entry.serviceName.characters.first;
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.title,
    required this.value,
    this.trailing,
    this.isMultiline = false,
  });

  final String title;
  final String value;
  final Widget? trailing;
  final bool isMultiline;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: isMultiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(value, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
