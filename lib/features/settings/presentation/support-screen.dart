import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({
    required this.accountCount,
    required this.passwordEntryCount,
    super.key,
  });

  final int accountCount;
  final int passwordEntryCount;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final SettingsLocalStore _settingsStore = SettingsLocalStore();
  final TextEditingController _detailsController = TextEditingController();

  bool _isPreparing = false;

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: const Text('Contact us'),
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
                    'Support details',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Describe the issue and copy a support summary you can send through your preferred support channel.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _InfoCard(
                    title: 'What to include',
                    body:
                        'Tell us what screen you were on, what you expected, and what happened instead.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _detailsController,
                    maxLines: 6,
                    minLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Issue details',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isPreparing ? null : _copySupportMessage,
                      child: Text(
                        _isPreparing
                            ? 'Preparing summary...'
                            : 'Copy support summary',
                      ),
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

  Future<void> _copySupportMessage() async {
    setState(() => _isPreparing = true);
    try {
      final settings = await _settingsStore.getSnapshot();
      final details = _detailsController.text.trim();
      final buffer = StringBuffer()
        ..writeln('Authenticator support summary')
        ..writeln('Generated: ${DateTime.now().toUtc().toIso8601String()}')
        ..writeln('Accounts: ${widget.accountCount}')
        ..writeln('Passwords: ${widget.passwordEntryCount}')
        ..writeln('Theme: ${SettingsSnapshot.themeModeId(settings.themeMode)}')
        ..writeln(
          'Apple Watch: ${settings.appleWatchEnabled ? 'enabled' : 'disabled'}',
        )
        ..writeln('Auto-lock: ${settings.autoLockTimeout.inSeconds}s')
        ..writeln(
          'OTP clipboard timeout: ${settings.otpClipboardTimeout.inSeconds}s',
        )
        ..writeln(
          'Password clipboard timeout: ${settings.passwordClipboardTimeout.inSeconds}s',
        );
      if (details.isNotEmpty) {
        buffer
          ..writeln()
          ..writeln('Issue details:')
          ..writeln(details);
      }

      await Clipboard.setData(ClipboardData(text: buffer.toString().trim()));
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Support summary copied.')),
        );
    } finally {
      if (mounted) {
        setState(() => _isPreparing = false);
      }
    }
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});

  final String title;
  final String body;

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
            const SizedBox(height: AppSpacing.sm),
            Text(body, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
