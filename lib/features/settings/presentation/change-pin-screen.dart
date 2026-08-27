import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/pin-indicator.dart';
import 'package:authenticator/features/onboarding/presentation/widgets/pin-keypad.dart';
import 'package:flutter/material.dart';

class ChangePinScreen extends StatefulWidget {
  const ChangePinScreen({
    required this.pinVerifierService,
    required this.hasExistingPin,
    super.key,
  });

  final PinVerifierService pinVerifierService;
  final bool hasExistingPin;

  @override
  State<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends State<ChangePinScreen> {
  _PinFlowStage _stage = _PinFlowStage.verifyCurrent;
  String _currentPin = '';
  String _newPin = '';
  String _confirmPin = '';
  bool _isBusy = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    if (!widget.hasExistingPin) {
      _stage = _PinFlowStage.enterNew;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: Text(widget.hasExistingPin ? 'Change PIN' : 'Create PIN'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stageTitle,
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    _stageDescription,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.huge),
                  Center(
                    child: PinIndicator(
                      length: _activePin.length,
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
                      enabled: !_isBusy,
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

  String get _stageTitle {
    return switch (_stage) {
      _PinFlowStage.verifyCurrent => 'Verify current PIN',
      _PinFlowStage.enterNew => 'Enter new PIN',
      _PinFlowStage.confirmNew => 'Confirm new PIN',
    };
  }

  String get _stageDescription {
    return switch (_stage) {
      _PinFlowStage.verifyCurrent => 'Enter your current 6-digit PIN first.',
      _PinFlowStage.enterNew => 'Choose a new 6-digit PIN for app lock.',
      _PinFlowStage.confirmNew => 'Repeat the new PIN to save it.',
    };
  }

  String get _activePin {
    return switch (_stage) {
      _PinFlowStage.verifyCurrent => _currentPin,
      _PinFlowStage.enterNew => _newPin,
      _PinFlowStage.confirmNew => _confirmPin,
    };
  }

  void _handleDigit(String digit) {
    if (_isBusy || _activePin.length >= 6) return;

    setState(() {
      _errorText = null;
      switch (_stage) {
        case _PinFlowStage.verifyCurrent:
          _currentPin += digit;
        case _PinFlowStage.enterNew:
          _newPin += digit;
        case _PinFlowStage.confirmNew:
          _confirmPin += digit;
      }
    });

    if (_activePin.length == 6) {
      _completeStage();
    }
  }

  void _handleBackspace() {
    if (_isBusy || _activePin.isEmpty) return;

    setState(() {
      _errorText = null;
      switch (_stage) {
        case _PinFlowStage.verifyCurrent:
          _currentPin = _currentPin.substring(0, _currentPin.length - 1);
        case _PinFlowStage.enterNew:
          _newPin = _newPin.substring(0, _newPin.length - 1);
        case _PinFlowStage.confirmNew:
          _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1);
      }
    });
  }

  Future<void> _completeStage() async {
    switch (_stage) {
      case _PinFlowStage.verifyCurrent:
        await _verifyCurrentPin();
      case _PinFlowStage.enterNew:
        setState(() {
          _stage = _PinFlowStage.confirmNew;
          _confirmPin = '';
        });
      case _PinFlowStage.confirmNew:
        await _saveNewPin();
    }
  }

  Future<void> _verifyCurrentPin() async {
    setState(() => _isBusy = true);
    final isValid = await widget.pinVerifierService.verifyPin(_currentPin);
    if (!mounted) return;

    if (isValid) {
      setState(() {
        _isBusy = false;
        _stage = _PinFlowStage.enterNew;
        _currentPin = '';
      });
      return;
    }

    setState(() {
      _isBusy = false;
      _currentPin = '';
      _errorText = 'Incorrect PIN. Try again.';
    });
  }

  Future<void> _saveNewPin() async {
    if (_newPin != _confirmPin) {
      setState(() {
        _stage = _PinFlowStage.enterNew;
        _newPin = '';
        _confirmPin = '';
        _errorText = 'PINs did not match. Enter the new PIN again.';
      });
      return;
    }

    setState(() => _isBusy = true);
    await widget.pinVerifierService.savePin(_newPin);
    if (!mounted) return;

    Navigator.of(context).pop(true);
  }
}

enum _PinFlowStage { verifyCurrent, enterNew, confirmNew }
