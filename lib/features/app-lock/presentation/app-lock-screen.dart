import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/pin-indicator.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/pin-keypad.dart';
import 'package:flutter/material.dart';

class AppLockScreen extends StatefulWidget {
  const AppLockScreen({
    required this.pinVerifierService,
    required this.onUnlocked,
    super.key,
  });

  final PinVerifierService pinVerifierService;
  final VoidCallback onUnlocked;

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  String _pin = '';
  bool _isVerifying = false;
  String? _errorText;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter PIN',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Unlock Authenticator',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  Center(
                    child: PinIndicator(
                      length: _pin.length,
                      hasError: _errorText != null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    height: 24,
                    child: Center(
                      child: Text(
                        _errorText ?? '',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: AppColors.red),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Center(
                    child: PinKeypad(
                      enabled: !_isVerifying,
                      onDigit: _handleDigit,
                      onBackspace: _handleBackspace,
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
  }
}
