import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/security/biometric-auth-service.dart';
import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/pin-indicator.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/pin-keypad.dart';
import 'package:flutter/material.dart';

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({
    required this.pinVerifierService,
    required this.biometricAuthService,
    required this.biometricsEnabled,
    required this.onUnlocked,
    required this.onStartOver,
    super.key,
  });

  final PinVerifierService pinVerifierService;
  final BiometricAuthService biometricAuthService;
  final bool biometricsEnabled;
  final VoidCallback onUnlocked;
  final VoidCallback onStartOver;

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  String _pin = '';
  bool _isVerifying = false;
  String? _errorText;
  bool _canUseBiometrics = false;

  @override
  void initState() {
    super.initState();
    _initBiometrics();
  }

  Future<void> _initBiometrics() async {
    if (!widget.biometricsEnabled) return;
    final available = await widget.biometricAuthService.isAvailable();
    if (!mounted) return;
    setState(() => _canUseBiometrics = available);
    if (available) {
      await _tryBiometricAuth();
    }
  }

  Future<void> _tryBiometricAuth() async {
    if (!mounted) return;
    setState(() => _isVerifying = true);

    final authenticated = await widget.biometricAuthService.authenticate();
    if (!mounted) return;

    if (authenticated) {
      widget.onUnlocked();
      return;
    }

    setState(() => _isVerifying = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape = constraints.maxWidth > constraints.maxHeight;
            final isCompactHeight = constraints.maxHeight < 680;
            final topPadding = isCompactHeight ? 12.0 : 32.0;
            final bottomPadding = isCompactHeight ? 8.0 : 24.0;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                topPadding,
                20,
                bottomPadding,
              ),
              child: isLandscape
                  ? Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: _buildLandscapeLayout(context),
                      ),
                    )
                  : _buildPortraitLayout(
                      context,
                      minHeight: constraints.maxHeight -
                          topPadding -
                          bottomPadding,
                      isCompactHeight: isCompactHeight,
                      headerGap: isCompactHeight
                          ? AppSpacing.xl
                          : AppSpacing.huge,
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, {bool isCompact = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter PIN',
          style: isCompact
              ? Theme.of(context).textTheme.headlineLarge
              : Theme.of(context).textTheme.displayLarge,
        ),
        SizedBox(height: isCompact ? AppSpacing.sm : AppSpacing.md),
        Text(
          'Unlock Authenticator',
          style: isCompact
              ? Theme.of(context).textTheme.bodySmall
              : Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildIndicatorAndError(
    BuildContext context, {
    bool isCompact = false,
  }) {
    return Column(
      children: [
        Center(
          child: PinIndicator(
            length: _pin.length,
            hasError: _errorText != null,
            padding: isCompact
                ? const EdgeInsets.symmetric(horizontal: 20, vertical: 14)
                : const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            spacing: isCompact ? 10 : 12,
            filledSize: isCompact ? 14 : 16,
            idleSize: isCompact ? 12 : 14,
          ),
        ),
        SizedBox(height: isCompact ? AppSpacing.sm : AppSpacing.md),
        SizedBox(
          height: isCompact ? 20 : 24,
          child: Center(
            child: Text(
              _errorText ?? '',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(
                color: AppColors.red,
                fontSize: isCompact ? 13 : null,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKeypadArea(BuildContext context, {bool isCompact = false}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PinKeypad(
          enabled: !_isVerifying,
          onDigit: _handleDigit,
          onBackspace: _handleBackspace,
          buttonSize: isCompact ? 64 : 76,
          gap: isCompact ? 8 : 16,
        ),
        SizedBox(height: isCompact ? AppSpacing.sm : AppSpacing.lg),
        if (_canUseBiometrics) ...[
          TextButton.icon(
            style: isCompact
                ? TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                  )
                : null,
            onPressed: _isVerifying ? null : _tryBiometricAuth,
            icon: const Icon(Icons.face_retouching_natural_rounded),
            label: const Text('Use Face ID / Biometrics'),
          ),
          SizedBox(height: isCompact ? 4 : AppSpacing.sm),
        ],
        TextButton(
          style: isCompact
              ? TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                )
              : null,
          onPressed: _isVerifying ? null : () => _showForgotPinDialog(context),
          child: const Text('Forgot PIN?'),
        ),
      ],
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context, {
    required double minHeight,
    required bool isCompactHeight,
    required double headerGap,
  }) {
    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 900,
            minHeight: minHeight.clamp(0, double.infinity),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context, isCompact: isCompactHeight),
              SizedBox(height: headerGap),
              _buildIndicatorAndError(context, isCompact: isCompactHeight),
              SizedBox(height: isCompactHeight ? AppSpacing.md : AppSpacing.xl),
              Center(
                child: _buildKeypadArea(
                  context,
                  isCompact: isCompactHeight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: AppSpacing.xl),
              _buildIndicatorAndError(context),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xl),
        Center(child: _buildKeypadArea(context)),
      ],
    );
  }

  void _handleDigit(String digit) {
    if (_pin.length >= 6 || _isVerifying) return;

    setState(() {
      _errorText = null;
      _pin += digit;
    });

    if (_pin.length == 6) {
      _verifyPin();
    }
  }

  void _handleBackspace() {
    if (_pin.isEmpty || _isVerifying) return;

    setState(() {
      _errorText = null;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _verifyPin() async {
    setState(() => _isVerifying = true);

    try {
      final isValid = await widget.pinVerifierService.verifyPin(_pin);
      if (!mounted) return;

      if (isValid) {
        widget.onUnlocked();
        return;
      }

      setState(() {
        _isVerifying = false;
        _pin = '';
        _errorText = 'Incorrect PIN. Try again.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _pin = '';
        _errorText = 'Error verifying PIN.';
      });
    }
  }

  Future<void> _showForgotPinDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.shield_outlined, size: 28),
          ),
          title: const Text('Forgot your PIN?'),
          content: const SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'All data in Authenticator is protected by end-to-end encryption. For security reasons, your PIN is never stored or accessed, so it cannot be reset or recovered.\n\n'
                  'You may try entering your password again. If you still cannot remember your password, the only way to continue using the app is to start over and reset the app.\n\n'
                  'Starting over will set Authenticator to a completely new state and permanently delete all data on this device.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.red,
                    foregroundColor: AppColors.white,
                  ),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    _showConfirmStartOverDialog(context);
                  },
                  child: const Text('Start Over'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _showConfirmStartOverDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded, size: 36, color: AppColors.red),
          title: const Text('Are you absolutely sure?'),
          content: const Text(
            'This action cannot be undone. All your authenticator accounts, secrets, and data will be permanently deleted from this device.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actions: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.red,
                    foregroundColor: AppColors.white,
                  ),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    widget.onStartOver();
                  },
                  child: const Text('Yes, Delete Everything'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                  ),
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
