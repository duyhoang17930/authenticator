import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/security/clipboard-security-service.dart';
import 'package:authenticator/core/widgets/app_primary_button.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:authenticator/services/password-generator-service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<String?> showPasswordGeneratorSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.appThemeColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _PasswordGeneratorSheet(),
  );
}

class _PasswordGeneratorSheet extends StatefulWidget {
  const _PasswordGeneratorSheet();

  @override
  State<_PasswordGeneratorSheet> createState() =>
      _PasswordGeneratorSheetState();
}

class _PasswordGeneratorSheetState extends State<_PasswordGeneratorSheet> {
  final PasswordGeneratorService _generator = PasswordGeneratorService();
  final SettingsLocalStore _settingsStore = SettingsLocalStore();
  PasswordGeneratorOptions _options = const PasswordGeneratorOptions();
  late String _password;

  @override
  void initState() {
    super.initState();
    _password = _generator.generate(_options);
  }

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: themeColors.separator,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Generate password',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: themeColors.background,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: SelectableText(
                  _password,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(letterSpacing: 0.6),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Length: ${_options.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Slider(
                value: _options.length.toDouble(),
                min: 8,
                max: 40,
                divisions: 32,
                label: '${_options.length}',
                onChanged: (value) {
                  _updateOptions(_options.copyWith(length: value.round()));
                },
              ),
              _PasswordGeneratorSwitch(
                label: 'Uppercase',
                value: _options.useUppercase,
                onChanged: (value) =>
                    _toggleOption(_options.copyWith(useUppercase: value)),
              ),
              _PasswordGeneratorSwitch(
                label: 'Lowercase',
                value: _options.useLowercase,
                onChanged: (value) =>
                    _toggleOption(_options.copyWith(useLowercase: value)),
              ),
              _PasswordGeneratorSwitch(
                label: 'Numbers',
                value: _options.useNumbers,
                onChanged: (value) =>
                    _toggleOption(_options.copyWith(useNumbers: value)),
              ),
              _PasswordGeneratorSwitch(
                label: 'Symbols',
                value: _options.useSymbols,
                onChanged: (value) =>
                    _toggleOption(_options.copyWith(useSymbols: value)),
              ),
              _PasswordGeneratorSwitch(
                label: 'Avoid ambiguous characters',
                value: _options.avoidAmbiguous,
                onChanged: (value) =>
                    _updateOptions(_options.copyWith(avoidAmbiguous: value)),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _regenerate,
                      child: const Text('Regenerate'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _copyPassword,
                      child: const Text('Copy'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              AppPrimaryButton(
                label: 'Use password',
                onPressed: () => Navigator.of(context).pop(_password),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleOption(PasswordGeneratorOptions updated) {
    if (!updated.useUppercase &&
        !updated.useLowercase &&
        !updated.useNumbers &&
        !updated.useSymbols) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Enable at least one character set.')),
        );
      return;
    }

    _updateOptions(updated);
  }

  void _updateOptions(PasswordGeneratorOptions updated) {
    setState(() {
      _options = updated;
      _password = _generator.generate(_options);
    });
  }

  void _regenerate() {
    setState(() {
      _password = _generator.generate(_options);
    });
  }

  Future<void> _copyPassword() async {
    final timeout = await _settingsStore.getPasswordClipboardTimeout();
    await ClipboardSecurityService.instance.copyText(
      _password,
      slot: ClipboardClearSlot.password,
      clearAfter: timeout,
    );
    await HapticFeedback.selectionClick();
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Password copied.')));
  }
}

class _PasswordGeneratorSwitch extends StatelessWidget {
  const _PasswordGeneratorSwitch({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.bluePrimary,
    );
  }
}
