import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:flutter/material.dart';

class AppleWatchSettingsScreen extends StatefulWidget {
  const AppleWatchSettingsScreen({
    required this.isEnabled,
    required this.onChanged,
    super.key,
  });

  final bool isEnabled;
  final Future<void> Function(bool value) onChanged;

  @override
  State<AppleWatchSettingsScreen> createState() =>
      _AppleWatchSettingsScreenState();
}

class _AppleWatchSettingsScreenState extends State<AppleWatchSettingsScreen> {
  late bool _isEnabled = widget.isEnabled;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text('Apple Watch'),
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
                    'Companion readiness',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Save whether this vault should stay ready for a future Apple Watch companion restore from encrypted backups.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: SwitchListTile.adaptive(
                      value: _isEnabled,
                      activeThumbColor: AppColors.bluePrimary,
                      title: const Text('Enable Apple Watch companion prep'),
                      subtitle: const Text(
                        'This preference is stored with your settings and included in encrypted backups.',
                      ),
                      onChanged: _toggle,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Use Sync in Settings whenever you want to create a fresh encrypted backup before setting up another device later.',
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

  Future<void> _toggle(bool value) async {
    setState(() => _isEnabled = value);
    await widget.onChanged(value);
  }
}
