import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/pin-indicator.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/pin-keypad.dart';
import 'package:flutter/material.dart';

class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({
    required this.onSkip,
    required this.onCompleted,
    super.key,
  });

  final VoidCallback onSkip;
  final ValueChanged<String> onCompleted;

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String _currentPin = '';
  String? _firstPin;
  String? _errorText;

  bool get _isConfirming => _firstPin != null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 640,
                    minHeight: constraints.maxHeight - 36,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: widget.onSkip,
                            child: const Text('Skip'),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Make your account\nmore secure',
                          style: Theme.of(context).textTheme.displayLarge,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _isConfirming
                              ? 'Repeat your 6-digit PIN'
                              : 'Enter 6 digits to create a PIN',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        Center(
                          child: PinIndicator(
                            length: _currentPin.length,
                            hasError: _errorText != null,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          height: 24,
                          child: Center(
                            child: Text(
                              _errorText ?? '',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.red),
                            ),
                          ),
                        ),
                        const Spacer(),
                        Center(
                          child: PinKeypad(
                            enabled: true,
                            onDigit: _handleDigit,
                            onBackspace: _handleBackspace,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _handleDigit(String digit) {
    if (_currentPin.length >= 6) return;

    setState(() {
      _errorText = null;
      _currentPin += digit;
    });

    if (_currentPin.length == 6) {
      _submitPin();
    }
  }

  void _handleBackspace() {
    if (_currentPin.isEmpty) return;

    setState(() {
      _errorText = null;
      _currentPin = _currentPin.substring(0, _currentPin.length - 1);
    });
  }

  void _submitPin() {
    if (!_isConfirming) {
      setState(() {
        _firstPin = _currentPin;
        _currentPin = '';
      });
      return;
    }

    if (_firstPin == _currentPin) {
      widget.onCompleted(_currentPin);
      return;
    }

    setState(() {
      _firstPin = null;
      _currentPin = '';
      _errorText = 'PINs did not match. Try again.';
    });
  }
}
