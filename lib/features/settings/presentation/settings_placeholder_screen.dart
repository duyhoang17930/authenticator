import 'dart:async';

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:authenticator/features/onboarding/data/onboarding-local-store.dart';
import 'package:authenticator/features/settings/presentation/app-icon-selection-screen.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';

class SettingsPlaceholderScreen extends StatefulWidget {
  const SettingsPlaceholderScreen({
    required this.themeMode,
    required this.onThemeModeChanged,
    super.key,
  });

  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode mode) onThemeModeChanged;

  @override
  State<SettingsPlaceholderScreen> createState() =>
      _SettingsPlaceholderScreenState();
}

class _SettingsPlaceholderScreenState extends State<SettingsPlaceholderScreen> {
  final SettingsLocalStore _settingsStore = SettingsLocalStore();
  final InAppReview _inAppReview = InAppReview.instance;

  bool _isAppleWatchEnabled = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadPreferences());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Settings', style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: AppSpacing.xl),
              _ProBanner(onTap: () => _showSoon('Pro upgrade continues next.')),
              const SizedBox(height: AppSpacing.xl),
              const _SettingsSectionLabel('General'),
              const SizedBox(height: AppSpacing.md),
              _SettingsGroup(
                children: [
                  _SettingsRow(
                    icon: Icons.cloud_outlined,
                    iconBackgroundColor: AppColors.green,
                    title: 'Sync',
                    subtitle: 'Secure backup is prepared for a later slice.',
                    onTap: () => _showSoon('Cloud sync continues next.'),
                  ),
                  _SettingsRow(
                    icon: Icons.wb_sunny_outlined,
                    iconBackgroundColor: AppColors.yellow,
                    title: 'Appearance',
                    subtitle: _themeModeLabel,
                    onTap: _showThemeModeSheet,
                    trailing: Switch.adaptive(
                      value: widget.themeMode != ThemeMode.dark,
                      onChanged: _toggleThemeMode,
                      activeThumbColor: AppColors.bluePrimary,
                    ),
                  ),
                  if (_showsAppIconSettings)
                    _SettingsRow(
                      icon: Icons.apps_rounded,
                      iconBackgroundColor: AppColors.bluePrimary,
                      title: 'Change app icon',
                      onTap: _openAppIconSelection,
                    ),
                  _SettingsRow(
                    icon: Icons.help_outline_rounded,
                    iconBackgroundColor: AppColors.orange,
                    title: 'How to use',
                    onTap: _openHowToUse,
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const _SettingsSectionLabel('Utilities'),
              const SizedBox(height: AppSpacing.md),
              _SettingsGroup(
                children: [
                  _SettingsRow(
                    icon: Icons.watch_outlined,
                    iconBackgroundColor: AppColors.turquoise,
                    title: 'Apple Watch',
                    subtitle:
                        'Prepare a watch companion for quick access later.',
                    onTap: () => _toggleAppleWatch(),
                    trailing: Switch.adaptive(
                      value: _isAppleWatchEnabled,
                      onChanged: _toggleAppleWatch,
                      activeThumbColor: AppColors.bluePrimary,
                    ),
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const _SettingsSectionLabel('App security'),
              const SizedBox(height: AppSpacing.md),
              _SettingsGroup(
                children: [
                  _SettingsRow(
                    icon: Icons.lock_outline_rounded,
                    iconBackgroundColor: AppColors.yellow,
                    title: 'App password',
                    subtitle: 'Review PIN, Face ID, and lock state.',
                    onTap: _openSecuritySettings,
                    showDivider: false,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              const _SettingsSectionLabel('About'),
              const SizedBox(height: AppSpacing.md),
              _SettingsGroup(
                children: [
                  _SettingsRow(
                    icon: Icons.mail_outline_rounded,
                    iconBackgroundColor: AppColors.bluePrimary,
                    title: 'Contact us',
                    subtitle: 'Let us know if you run into any issues.',
                    onTap: () =>
                        _showSoon('Support contact is not configured yet.'),
                  ),
                  _SettingsRow(
                    icon: Icons.star_outline_rounded,
                    iconBackgroundColor: AppColors.green,
                    title: 'Rate us',
                    onTap: _requestReview,
                  ),
                  _SettingsRow(
                    icon: Icons.description_outlined,
                    iconBackgroundColor: AppColors.orange,
                    title: 'Terms of use',
                    onTap: () => _showSoon('Terms link is not configured yet.'),
                  ),
                  _SettingsRow(
                    icon: Icons.shield_outlined,
                    iconBackgroundColor: AppColors.turquoise,
                    title: 'Privacy policy',
                    onTap: () =>
                        _showSoon('Privacy link is not configured yet.'),
                    showDivider: false,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openHowToUse() {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const _HowToUseScreen()));
  }

  Future<void> _openAppIconSelection() {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AppIconSelectionScreen()));
  }

  Future<void> _openSecuritySettings() {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const _SecuritySettingsScreen()));
  }

  Future<void> _loadPreferences() async {
    final appleWatchEnabled = await _settingsStore.isAppleWatchEnabled();
    if (!mounted) return;

    setState(() {
      _isAppleWatchEnabled = appleWatchEnabled;
    });
  }

  bool get _showsAppIconSettings {
    return false;
  }

  String get _themeModeLabel {
    return switch (widget.themeMode) {
      ThemeMode.dark => 'Dark mode',
      ThemeMode.system => 'System',
      ThemeMode.light => 'Light mode',
    };
  }

  Future<void> _showThemeModeSheet() async {
    final mode = await showModalBottomSheet<ThemeMode>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.separator,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Appearance',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Choose how this preference should be remembered.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                for (final option in ThemeMode.values) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_labelForThemeMode(option)),
                    trailing: option == widget.themeMode
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppColors.bluePrimary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(option),
                  ),
                  if (option != ThemeMode.values.last)
                    const Divider(height: 1, color: AppColors.separator),
                ],
              ],
            ),
          ),
        );
      },
    );
    if (mode == null || !mounted) return;

    await _setThemeMode(mode);
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    await widget.onThemeModeChanged(mode);
  }

  Future<void> _toggleThemeMode(bool value) {
    return _setThemeMode(value ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> _toggleAppleWatch([bool? value]) async {
    final nextValue = value ?? !_isAppleWatchEnabled;
    setState(() {
      _isAppleWatchEnabled = nextValue;
    });
    await _settingsStore.setAppleWatchEnabled(nextValue);
    if (!mounted) return;

    _showSoon(
      nextValue
          ? 'Apple Watch preference saved.'
          : 'Apple Watch preference disabled.',
    );
  }

  Future<void> _requestReview() async {
    try {
      final isAvailable = await _inAppReview.isAvailable();
      if (!isAvailable) {
        if (!mounted) return;
        _showSoon('In-app review is not available on this device yet.');
        return;
      }

      await _inAppReview.requestReview();
    } catch (_) {
      if (!mounted) return;
      _showSoon('In-app review could not be opened right now.');
    }
  }

  String _labelForThemeMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System',
    };
  }

  void _showSoon(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _ProBanner extends StatelessWidget {
  const _ProBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.blackButton,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 52,
              child: Stack(
                children: const [
                  Positioned(
                    left: 0,
                    top: 8,
                    child: _BannerIconBubble(
                      icon: Icons.shield_outlined,
                      backgroundColor: AppColors.bluePrimary,
                    ),
                  ),
                  Positioned(
                    left: 30,
                    top: 0,
                    child: _BannerIconBubble(
                      icon: Icons.lock_outline_rounded,
                      backgroundColor: AppColors.orange,
                    ),
                  ),
                  Positioned(
                    left: 62,
                    top: 10,
                    child: _BannerIconBubble(
                      icon: Icons.key_outlined,
                      backgroundColor: AppColors.green,
                    ),
                  ),
                  Positioned(
                    left: 94,
                    top: 2,
                    child: _BannerIconBubble(
                      icon: Icons.cloud_outlined,
                      backgroundColor: AppColors.turquoise,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Upgrade to Pro 👑',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.white,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Secure cloud backup and unlimited account management.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerIconBubble extends StatelessWidget {
  const _BannerIconBubble({required this.icon, required this.backgroundColor});

  final IconData icon;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Icon(icon, color: AppColors.white, size: 18),
    );
  }
}

class _SettingsSectionLabel extends StatelessWidget {
  const _SettingsSectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label, style: Theme.of(context).textTheme.titleLarge);
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconBackgroundColor,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.showDivider = true,
  });

  final IconData icon;
  final Color iconBackgroundColor;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  _SettingsIconTile(
                    icon: icon,
                    backgroundColor: iconBackgroundColor,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null)
                    trailing!
                  else
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                      size: 22,
                    ),
                ],
              ),
            ),
            if (showDivider)
              const Padding(
                padding: EdgeInsets.only(left: 70),
                child: Divider(height: 1, color: AppColors.separator),
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingsIconTile extends StatelessWidget {
  const _SettingsIconTile({required this.icon, required this.backgroundColor});

  final IconData icon;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.white, size: 20),
    );
  }
}

class _HowToUseScreen extends StatelessWidget {
  const _HowToUseScreen();

  static const _topics = [
    _GuideTopic(
      'Add an authenticator account',
      'Choose Accounts, tap Add new, then scan a QR code or fill the manual form to save the provider, account name, and secret.',
    ),
    _GuideTopic(
      'Scan a QR code',
      'Open the QR scanner and point the camera at an otpauth setup code. Review the parsed account before saving it to the vault.',
    ),
    _GuideTopic(
      'Copy a one-time code',
      'Open the Accounts tab and use the overflow menu on any account card to copy the current OTP code when you need it.',
    ),
    _GuideTopic(
      'Save passwords',
      'Open Passwords, pick a template or add a custom entry, then save the service name, account name, password, and notes.',
    ),
    _GuideTopic(
      'Turn on Face ID',
      'Enable biometrics during onboarding first. The security settings screen shows whether biometric protection is already available.',
    ),
    _GuideTopic(
      'Prepare sync',
      'Sync architecture is reserved for the Pro slice. Your current accounts and passwords stay encrypted on this device for now.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text('How to use'),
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
                    'Quick guides',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Learn the core flows without leaving the app.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  for (final topic in _topics) ...[
                    _GuideTopicCard(topic: topic),
                    if (topic != _topics.last)
                      const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideTopicCard extends StatelessWidget {
  const _GuideTopicCard({required this.topic});

  final _GuideTopic topic;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          iconColor: AppColors.textSecondary,
          collapsedIconColor: AppColors.textSecondary,
          title: Text(
            topic.title,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          children: [
            Text(topic.body, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _SecuritySettingsScreen extends StatefulWidget {
  const _SecuritySettingsScreen();

  @override
  State<_SecuritySettingsScreen> createState() =>
      _SecuritySettingsScreenState();
}

class _SecuritySettingsScreenState extends State<_SecuritySettingsScreen> {
  final OnboardingLocalStore _onboardingStore = OnboardingLocalStore();
  final PinVerifierService _pinVerifierService = PinVerifierService(
    const FlutterSecureStorageService(),
  );
  final SettingsLocalStore _settingsStore = SettingsLocalStore();

  late Future<_SecuritySnapshot> _snapshotFuture;

  @override
  void initState() {
    super.initState();
    _snapshotFuture = _loadSnapshot();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        title: const Text('App security'),
      ),
      body: SafeArea(
        child: FutureBuilder<_SecuritySnapshot>(
          future: _snapshotFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            final data =
                snapshot.data ??
                const _SecuritySnapshot(
                  hasPin: false,
                  biometricsEnabled: false,
                  autoLockTimeout: Duration(seconds: 30),
                  otpClipboardTimeout: Duration(seconds: 30),
                  passwordClipboardTimeout: Duration(seconds: 60),
                );

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current protection',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Review the lock methods already configured for this device.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SettingsGroup(
                        children: [
                          _SettingsRow(
                            icon: Icons.password_rounded,
                            iconBackgroundColor: AppColors.yellow,
                            title: 'PIN',
                            subtitle: data.hasPin ? 'Enabled' : 'Not enabled',
                          ),
                          _SettingsRow(
                            icon: Icons.face_retouching_natural_rounded,
                            iconBackgroundColor: AppColors.turquoise,
                            title: 'Face ID / Biometrics',
                            subtitle: data.biometricsEnabled
                                ? 'Enabled'
                                : 'Not enabled',
                            showDivider: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const _SettingsSectionLabel('Next security controls'),
                      const SizedBox(height: AppSpacing.md),
                      _SettingsGroup(
                        children: [
                          _SettingsRow(
                            icon: Icons.lock_reset_rounded,
                            iconBackgroundColor: AppColors.bluePrimary,
                            title: 'Change PIN',
                            subtitle: data.hasPin
                                ? 'PIN reset flow continues next.'
                                : 'Create a PIN from onboarding first.',
                            onTap: () => _showSoon(
                              data.hasPin
                                  ? 'PIN reset continues next.'
                                  : 'Create a PIN in onboarding first.',
                            ),
                          ),
                          _SettingsRow(
                            icon: Icons.timer_outlined,
                            iconBackgroundColor: AppColors.orange,
                            title: 'Auto-lock timeout',
                            subtitle: _autoLockLabel(data.autoLockTimeout),
                            onTap: () =>
                                _showAutoLockSheet(data.autoLockTimeout),
                          ),
                          _SettingsRow(
                            icon: Icons.copy_all_rounded,
                            iconBackgroundColor: AppColors.turquoise,
                            title: 'OTP clipboard timeout',
                            subtitle: _clipboardTimeoutLabel(
                              data.otpClipboardTimeout,
                            ),
                            onTap: () => _showClipboardTimeoutSheet(
                              title: 'OTP clipboard timeout',
                              description:
                                  'Choose when authenticator codes and setup keys should be cleared after copying.',
                              selected: data.otpClipboardTimeout,
                              onSelected: _settingsStore.setOtpClipboardTimeout,
                            ),
                          ),
                          _SettingsRow(
                            icon: Icons.password_rounded,
                            iconBackgroundColor: AppColors.bluePrimary,
                            title: 'Password clipboard timeout',
                            subtitle: _clipboardTimeoutLabel(
                              data.passwordClipboardTimeout,
                            ),
                            onTap: () => _showClipboardTimeoutSheet(
                              title: 'Password clipboard timeout',
                              description:
                                  'Choose when copied passwords and usernames should be cleared from the clipboard.',
                              selected: data.passwordClipboardTimeout,
                              onSelected:
                                  _settingsStore.setPasswordClipboardTimeout,
                            ),
                            showDivider: false,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<_SecuritySnapshot> _loadSnapshot() async {
    final hasPin = await _pinVerifierService.hasPin();
    final biometricsEnabled = await _onboardingStore.isBiometricsEnabled();
    final autoLockTimeout = await _settingsStore.getAutoLockTimeout();
    final otpClipboardTimeout = await _settingsStore.getOtpClipboardTimeout();
    final passwordClipboardTimeout = await _settingsStore
        .getPasswordClipboardTimeout();
    return _SecuritySnapshot(
      hasPin: hasPin,
      biometricsEnabled: biometricsEnabled,
      autoLockTimeout: autoLockTimeout,
      otpClipboardTimeout: otpClipboardTimeout,
      passwordClipboardTimeout: passwordClipboardTimeout,
    );
  }

  Future<void> _showAutoLockSheet(Duration selected) async {
    final options = _autoLockOptions;
    final duration = await showModalBottomSheet<Duration>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.separator,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Auto-lock timeout',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Choose when the app should require your PIN again after backgrounding.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                for (final option in options) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_autoLockLabel(option)),
                    trailing: option == selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppColors.bluePrimary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(option),
                  ),
                  if (option != options.last)
                    const Divider(height: 1, color: AppColors.separator),
                ],
              ],
            ),
          ),
        );
      },
    );
    if (duration == null || !mounted) return;

    await _settingsStore.setAutoLockTimeout(duration);
    if (!mounted) return;

    setState(() {
      _snapshotFuture = _loadSnapshot();
    });
  }

  Future<void> _showClipboardTimeoutSheet({
    required String title,
    required String description,
    required Duration selected,
    required Future<void> Function(Duration value) onSelected,
  }) async {
    final options = _clipboardTimeoutOptions;
    final duration = await showModalBottomSheet<Duration>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.separator,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(title, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                for (final option in options) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_clipboardTimeoutLabel(option)),
                    trailing: option == selected
                        ? const Icon(
                            Icons.check_rounded,
                            color: AppColors.bluePrimary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(option),
                  ),
                  if (option != options.last)
                    const Divider(height: 1, color: AppColors.separator),
                ],
              ],
            ),
          ),
        );
      },
    );
    if (duration == null || !mounted) return;

    await onSelected(duration);
    if (!mounted) return;

    setState(() {
      _snapshotFuture = _loadSnapshot();
    });
  }

  String _autoLockLabel(Duration duration) {
    if (duration == Duration.zero) return 'Lock immediately when leaving';
    if (duration == const Duration(seconds: 30)) return 'Lock after 30 seconds';
    if (duration == const Duration(minutes: 1)) return 'Lock after 1 minute';
    if (duration == const Duration(minutes: 5)) return 'Lock after 5 minutes';
    return 'Lock after ${duration.inSeconds} seconds';
  }

  String _clipboardTimeoutLabel(Duration duration) {
    if (duration == Duration.zero) return 'Do not clear automatically';
    if (duration == const Duration(seconds: 30)) {
      return 'Clear after 30 seconds';
    }
    if (duration == const Duration(minutes: 1)) return 'Clear after 1 minute';
    return 'Clear after ${duration.inSeconds} seconds';
  }

  List<Duration> get _autoLockOptions => const [
    Duration.zero,
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 5),
  ];

  List<Duration> get _clipboardTimeoutOptions => const [
    Duration.zero,
    Duration(seconds: 30),
    Duration(minutes: 1),
  ];

  void _showSoon(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SecuritySnapshot {
  const _SecuritySnapshot({
    required this.hasPin,
    required this.biometricsEnabled,
    required this.autoLockTimeout,
    required this.otpClipboardTimeout,
    required this.passwordClipboardTimeout,
  });

  final bool hasPin;
  final bool biometricsEnabled;
  final Duration autoLockTimeout;
  final Duration otpClipboardTimeout;
  final Duration passwordClipboardTimeout;
}

class _GuideTopic {
  const _GuideTopic(this.title, this.body);

  final String title;
  final String body;
}
