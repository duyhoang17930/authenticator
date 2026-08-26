import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<bool> showCopySetupKeyAccessDialog(
  BuildContext context,
  PinVerifierService pinVerifierService,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Copy setup key?'),
        content: const Text(
          'Setup keys are sensitive. Anyone with this key can add this authenticator account on another device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continue'),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return false;

  final hasPin = await pinVerifierService.hasPin();
  if (!context.mounted || !hasPin) return context.mounted;

  return _showPinVerificationDialog(context, pinVerifierService);
}

Future<bool> _showPinVerificationDialog(
  BuildContext context,
  PinVerifierService pinVerifierService,
) async {
  final controller = TextEditingController();
  var pin = '';
  var errorText = '';
  var isVerifying = false;

  final verified = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> verifyPin() async {
            if (pin.length != 6 || isVerifying) return;

            setState(() {
              isVerifying = true;
              errorText = '';
            });

            final isValid = await pinVerifierService.verifyPin(pin);
            if (!context.mounted) return;

            if (isValid) {
              Navigator.of(context).pop(true);
              return;
            }

            controller.clear();
            setState(() {
              isVerifying = false;
              errorText = 'Incorrect PIN. Try again.';
              pin = '';
            });
          }

          return AlertDialog(
            title: const Text('Verify PIN'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Enter your app PIN to copy the setup key.'),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  autofocus: true,
                  obscureText: true,
                  enabled: !isVerifying,
                  maxLength: 6,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    hintText: '6-digit PIN',
                    counterText: '',
                    errorText: errorText.isEmpty ? null : errorText,
                  ),
                  onChanged: (value) {
                    setState(() {
                      pin = value;
                      errorText = '';
                    });
                  },
                  onSubmitted: (_) => verifyPin(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isVerifying
                    ? null
                    : () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: pin.length == 6 && !isVerifying ? verifyPin : null,
                child: isVerifying
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Verify'),
              ),
            ],
          );
        },
      );
    },
  );

  controller.dispose();
  return verified ?? false;
}
