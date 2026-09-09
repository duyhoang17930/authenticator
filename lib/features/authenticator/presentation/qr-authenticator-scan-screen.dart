import 'dart:async';

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/features/authenticator/presentation/authenticator-account-preview-screen.dart';
import 'package:authenticator/features/authenticator/presentation/manual-authenticator-entry-screen.dart';
import 'package:authenticator/features/authenticator/presentation/widgets/qr-authenticator-scan-overlay.dart';
import 'package:authenticator/features/settings/presentation/how_to_use_screen.dart';
import 'package:authenticator/services/otpauth-parser.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QrAuthenticatorScanScreen extends StatefulWidget {
  const QrAuthenticatorScanScreen({super.key});

  @override
  State<QrAuthenticatorScanScreen> createState() =>
      _QrAuthenticatorScanScreenState();
}

class _QrAuthenticatorScanScreenState extends State<QrAuthenticatorScanScreen> {
  static const _tipDismissedKey = 'scan_qr_tip_dismissed';

  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );
  final _parser = OtpAuthParser();
  final _imagePicker = ImagePicker();
  bool _isHandlingDetection = false;
  bool _isImporting = false;
  String? _scanFeedback;

  bool _showTip = false;
  Timer? _tipTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkTipVisibility();
    });
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    unawaited(_controller.dispose());
    super.dispose();
  }

  Future<void> _checkTipVisibility() async {
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final dismissed = prefs.getBool(_tipDismissedKey) ?? false;
    if (!mounted || dismissed) return;

    setState(() => _showTip = true);
    // Auto-dismiss after 12 seconds
    _tipTimer = Timer(const Duration(seconds: 12), () {
      if (mounted) setState(() => _showTip = false);
    });
  }

  Future<void> _dismissTipForever() async {
    _tipTimer?.cancel();
    if (mounted) setState(() => _showTip = false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_tipDismissedKey, true);
  }

  void _dismissTip() {
    _tipTimer?.cancel();
    if (mounted) setState(() => _showTip = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 0,
        centerTitle: true,
        title: const Text('Scan QR code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_rounded),
            tooltip: 'How to use',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HowToUseScreen()),
              );
            },
          ),
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, value, _) {
              final unavailable = value.torchState == TorchState.unavailable;
              final enabled = value.torchState == TorchState.on;

              // Hide flash button entirely when device has no torch
              if (unavailable) return const SizedBox.shrink();

              return IconButton(
                onPressed: _controller.toggleTorch,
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
              isImporting: _isImporting,
              showTip: _showTip,
              onPickPhoto: _pickPhoto,
              onPickFile: _pickFile,
              onManualEntry: _openManualSetup,
              onDismissTip: _dismissTip,
              onDismissTipForever: _dismissTipForever,
            ),
          );
        },
      ),
    );
  }

  Rect _scanWindowFor(Size size) {
    final edge = (size.shortestSide * 0.62).clamp(160.0, 280.0).toDouble();

    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.34),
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
      await _controller.stop();
      await _reviewRawValue(rawValue);
    } finally {
      _isHandlingDetection = false;
    }
  }

  Future<void> _pickPhoto() async {
    await _importImage(
      pickPath: () async {
        final image = await _imagePicker.pickImage(
          source: ImageSource.gallery,
          requestFullMetadata: false,
        );
        return image?.path;
      },
    );
  }

  Future<void> _pickFile() async {
    await _importImage(
      pickPath: () async {
        final result = await FilePicker.pickFiles(
          type: FileType.image,
          allowMultiple: false,
        );
        if (result == null || result.files.isEmpty) {
          return null;
        }
        return result.files.first.path;
      },
    );
  }

  Future<void> _importImage({
    required Future<String?> Function() pickPath,
  }) async {
    if (_isHandlingDetection || _isImporting) return;

    setState(() {
      _isImporting = true;
      _scanFeedback = null;
    });

    try {
      await _controller.stop();
      final path = await pickPath();
      if (!mounted) return;

      if (path == null || path.trim().isEmpty) {
        await _resumeScanner();
        return;
      }

      final capture = await _controller.analyzeImage(path);
      final rawValue = capture == null ? null : _firstRawValue(capture);
      if (!mounted) return;

      if (rawValue == null) {
        const message = 'No QR code found in the selected image.';
        setState(() => _scanFeedback = message);
        _showMessage(message);
        await _resumeScanner();
        return;
      }

      await _reviewRawValue(rawValue);
    } catch (_) {
      if (!mounted) return;

      const message = 'Could not import a QR code from that image.';
      setState(() => _scanFeedback = message);
      _showMessage(message);
      await _resumeScanner();
    } finally {
      if (mounted) {
        setState(() => _isImporting = false);
      }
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
      'Unsupported URI scheme.' =>
        'This QR code is not an authenticator setup QR.',
      'Only TOTP URIs are supported.' =>
        'Only TOTP authenticator QR codes are supported.',
      _ => 'This QR code could not be imported.',
    };
  }

  Future<void> _reviewRawValue(String rawValue) async {
    try {
      final draft = _parser.parse(rawValue);
      if (!mounted) return;

      setState(() => _scanFeedback = null);
      final savedDraft = await Navigator.of(context)
          .push<AuthenticatorAccountDraft>(
            MaterialPageRoute(
              builder: (_) => AuthenticatorAccountPreviewScreen(draft: draft),
            ),
          );
      if (!mounted) return;

      if (savedDraft != null) {
        Navigator.of(context).pop(savedDraft);
        return;
      }

      await _resumeScanner();
    } on FormatException catch (error) {
      if (!mounted) return;

      final message = _friendlyMessage(error);
      setState(() => _scanFeedback = message);
      _showMessage(message);
      await _resumeScanner();
    } catch (_) {
      if (!mounted) return;

      const message = 'Could not read this QR code.';
      setState(() => _scanFeedback = message);
      _showMessage(message);
      await _resumeScanner();
    }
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

    await _resumeScanner();
  }

  Future<void> _resumeScanner() async {
    try {
      await _controller.start();
    } catch (_) {}
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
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
