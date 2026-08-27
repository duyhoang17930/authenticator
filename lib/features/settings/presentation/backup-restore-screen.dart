import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/security/clipboard-security-service.dart';
import 'package:authenticator/features/settings/data/vault-backup-service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({
    required this.accountCount,
    required this.passwordEntryCount,
    required this.onThemeModeRestored,
    required this.onVaultRestored,
    super.key,
  });

  final int accountCount;
  final int passwordEntryCount;
  final Future<void> Function(ThemeMode mode) onThemeModeRestored;
  final Future<void> Function() onVaultRestored;

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  final VaultBackupService _backupService = VaultBackupService();
  final TextEditingController _exportPassphraseController =
      TextEditingController();
  final TextEditingController _exportConfirmController =
      TextEditingController();
  final TextEditingController _restorePassphraseController =
      TextEditingController();
  final TextEditingController _restoreBackupController =
      TextEditingController();

  String? _generatedBackup;
  bool _isExporting = false;
  bool _isRestoring = false;

  @override
  void dispose() {
    _exportPassphraseController.dispose();
    _exportConfirmController.dispose();
    _restorePassphraseController.dispose();
    _restoreBackupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: const Text('Sync'),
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
                  Text(
                    'Encrypted backup',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Create a passphrase-protected vault backup or restore one on this device.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _SummaryCard(
                    accountCount: widget.accountCount,
                    passwordEntryCount: widget.passwordEntryCount,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _SectionCard(
                    title: 'Create backup',
                    children: [
                      TextField(
                        controller: _exportPassphraseController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Passphrase',
                          hintText: 'Use at least 8 characters',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _exportConfirmController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm passphrase',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _isExporting ? null : _createBackup,
                          child: Text(
                            _isExporting
                                ? 'Creating backup...'
                                : 'Create backup',
                          ),
                        ),
                      ),
                      if (_generatedBackup != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: themeColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: SelectableText(_generatedBackup!),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _copyBackup,
                            child: const Text('Copy backup'),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _SectionCard(
                    title: 'Restore backup',
                    children: [
                      TextField(
                        controller: _restoreBackupController,
                        maxLines: 8,
                        minLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Backup',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _restorePassphraseController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Passphrase',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _isRestoring ? null : _restoreBackup,
                          child: Text(
                            _isRestoring
                                ? 'Restoring backup...'
                                : 'Restore backup',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createBackup() async {
    final passphrase = _exportPassphraseController.text.trim();
    final confirmPassphrase = _exportConfirmController.text.trim();
    if (passphrase.length < 8) {
      _showMessage('Use a passphrase with at least 8 characters.');
      return;
    }
    if (passphrase != confirmPassphrase) {
      _showMessage('The passphrases do not match.');
      return;
    }

    setState(() => _isExporting = true);
    try {
      final backup = await _backupService.exportBackup(passphrase: passphrase);
      if (!mounted) return;
      setState(() => _generatedBackup = backup);
      _showMessage('Encrypted backup created.');
    } on VaultBackupException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _copyBackup() async {
    final backup = _generatedBackup;
    if (backup == null) return;

    await ClipboardSecurityService.instance.copyText(
      backup,
      slot: ClipboardClearSlot.password,
      clearAfter: const Duration(minutes: 1),
    );
    await HapticFeedback.selectionClick();
    if (!mounted) return;

    _showMessage('Backup copied.');
  }

  Future<void> _restoreBackup() async {
    setState(() => _isRestoring = true);
    try {
      final result = await _backupService.restoreBackup(
        backupCode: _restoreBackupController.text,
        passphrase: _restorePassphraseController.text,
      );
      await widget.onThemeModeRestored(result.settings.themeMode);
      await widget.onVaultRestored();
      if (!mounted) return;

      _showMessage(
        'Restored ${result.restoredAccountCount} accounts and ${result.restoredPasswordCount} passwords.',
      );
    } on VaultBackupException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) {
        setState(() => _isRestoring = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.accountCount,
    required this.passwordEntryCount,
  });

  final int accountCount;
  final int passwordEntryCount;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: _SummaryValue(label: 'Accounts', value: '$accountCount'),
            ),
            Expanded(
              child: _SummaryValue(
                label: 'Passwords',
                value: '$passwordEntryCount',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            ...children,
          ],
        ),
      ),
    );
  }
}
