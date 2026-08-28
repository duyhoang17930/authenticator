import 'dart:async';

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/features/authenticator/presentation/authenticator-account-preview-screen.dart';
import 'package:authenticator/features/authenticator/presentation/manual-authenticator-entry-screen.dart';
import 'package:authenticator/features/authenticator/presentation/widgets/qr-authenticator-scan-overlay.dart';
import 'package:authenticator/features/help/presentation/help_screen.dart';
import 'package:authenticator/services/otpauth-parser.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrAuthenticatorScanScreen extends StatefulWidget {
  const QrAuthenticatorScanScreen({super.key});

  @override
  State<QrAuthenticatorScanScreen> createState() => _QrAuthenticatorScanScreenState();
}

class _QrAuthenticatorScanScreenState extends State<QrAuthenticatorScanScreen> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  final _parser = OtpAuthParser();
  bool _isHandlingDetection = false;
  String? _scanFeedback;

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: const Text('Scan QR code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const HelpScreen(),
                ),
              );
            },
          ),
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, value, _) {
              final unavailable = value.torchState == TorchState.unavailable;
              final enabled = value.torchState == TorchState.on;

              return IconButton(
                onPressed: unavailable ? null : _controller.toggleTorch,
                icon: Icon(
                  enabled ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                ),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final scanWindow = _scanWindowFor(constraints.biggest);

          return MobileScanner(
            controller: _controller,
            scanWindow: scanWindow,
            onDetect: _handleDetection,
            errorBuilder: (context, error) => _ScannerErrorView(
              message: error.errorDetails?.message ?? error.errorCode.message,
            ),
            overlayBuilder: (context, constraints) => QrAuthenticatorScanOverlay(
              controller: _controller,
              scanWindow: scanWindow,
              message: _scanFeedback,
              onManualEntry: _openManualSetup,
              onImagePicker: _pickAndAnalyzeImage,
            ),
          );
        },
      ),
    );
  }

  Rect _scanWindowFor(Size size) {
    final edge = (size.shortestSide * 0.68).clamp(160.0, 320.0).toDouble();

    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.42),
      width: edge,
      height: edge,
    );
  }

  Future<void> _handleDetection(BarcodeCapture capture) async {
    if (_isHandlingDetection) return;

    final rawValue = _firstRawValue(capture);
    if (rawValue == null) return;

    _isHandlingDetection = true;

    try {
      final draft = _parser.parse(rawValue);
      if (!mounted) return;

      setState(() => _scanFeedback = null);
      await _controller.stop();
      if (!mounted) return;

      final savedDraft = await Navigator.of(context).push<AuthenticatorAccountDraft>(
        MaterialPageRoute(
          builder: (_) => AuthenticatorAccountPreviewScreen(draft: draft),
        ),
      );
      if (!mounted) return;

      if (savedDraft != null) {
        Navigator.of(context).pop(savedDraft);
        return;
      }

      await _controller.start();
    } on FormatException catch (error) {
      if (!mounted) return;

      final message = _friendlyMessage(error);
      setState(() => _scanFeedback = message);
      _showMessage(message);
    } catch (_) {
      if (!mounted) return;

      const message = 'Could not read this QR code.';
      setState(() => _scanFeedback = message);
      _showMessage(message);
    } finally {
      _isHandlingDetection = false;
    }
  }

  String? _firstRawValue(BarcodeCapture capture) {
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue?.trim();
      if (value != null && value.isNotEmpty) return value;
    }

    return null;
  }

  String _friendlyMessage(FormatException error) {
    return switch (error.message.toString()) {
      'Unsupported URI scheme.' => 'This QR code is not an authenticator setup QR.',
      'Only TOTP URIs are supported.' => 'Only TOTP authenticator QR codes are supported.',
      _ => 'This QR code could not be imported.',
    };
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openManualSetup() async {
    await _controller.stop();
    if (!mounted) return;

    final savedDraft = await Navigator.of(context).push<AuthenticatorAccountDraft>(
      MaterialPageRoute(
        builder: (_) => const ManualAuthenticatorEntryScreen(),
      ),
    );
    if (!mounted) return;

    if (savedDraft != null) {
      Navigator.of(context).pop(savedDraft);
      return;
    }

    await _controller.start();
  }

  Future<void> _pickAndAnalyzeImage() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: ImageSource.gallery);
      if (file == null || !mounted) return;

      final dynamic result = await _controller.analyzeImage(file.path);
      final bool isSuccess = result == true || (result != null && result != false);
      if (!isSuccess && mounted) {
        _showMessage('No QR code found in this image.');
      }
      // Note: If result is BarcodeCapture, we could pass it to _handleDetection(result),
      // but mobile_scanner usually triggers the onDetect callback automatically for analyzeImage anyway.
      if (result != null && result != true && result != false) {
        // Just in case it returned BarcodeCapture and didn't trigger onDetect
        _handleDetection(result);
      }
    } catch (e) {
      if (mounted) _showMessage('Could not analyze image.');
    }
  }
}

class _ScannerErrorView extends StatelessWidget {
  const _ScannerErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                color: AppColors.white,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
