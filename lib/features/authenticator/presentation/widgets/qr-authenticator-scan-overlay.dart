import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrAuthenticatorScanOverlay extends StatelessWidget {
  const QrAuthenticatorScanOverlay({
    required this.controller,
    required this.scanWindow,
    required this.onPickPhoto,
    required this.onPickFile,
    super.key,
    this.isImporting = false,
    this.message,
  });

  final MobileScannerController controller;
  final Rect scanWindow;
  final Future<void> Function() onPickPhoto;
  final Future<void> Function() onPickFile;
  final bool isImporting;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: ScanWindowOverlay(
            controller: controller,
            scanWindow: scanWindow,
            borderColor: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.card),
            borderWidth: 3,
            color: const Color(0xA6000000),
          ),
        ),
        Positioned(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          bottom: AppSpacing.xxl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message != null) ...[
                _OverlayNotice(
                  icon: Icons.info_outline_rounded,
                  accentColor: AppColors.red,
                  text: message!,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              const _OverlayNotice(
                icon: Icons.qr_code_2_rounded,
                accentColor: AppColors.bluePrimary,
                text:
                    'Scan an otpauth QR code or import one from a photo or file.',
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _OverlayActionButton(
                      icon: Icons.photo_library_outlined,
                      label: 'Photo',
                      isBusy: isImporting,
                      onPressed: isImporting ? null : onPickPhoto,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _OverlayActionButton(
                      icon: Icons.attach_file_rounded,
                      label: 'File',
                      isBusy: isImporting,
                      onPressed: isImporting ? null : onPickFile,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OverlayActionButton extends StatelessWidget {
  const _OverlayActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.isBusy = false,
  });

  final IconData icon;
  final String label;
  final Future<void> Function()? onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed == null
          ? null
          : () async {
              await onPressed!();
            },
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.white,
        side: BorderSide(color: AppColors.white.withValues(alpha: 0.4)),
        backgroundColor: const Color(0x33111111),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isBusy) ...[
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
              ),
            ),
          ] else ...[
            Icon(icon, size: 18),
          ],
          const SizedBox(width: AppSpacing.sm),
          Text(label),
        ],
      ),
    );
  }
}

class _OverlayNotice extends StatelessWidget {
  const _OverlayNotice({
    required this.icon,
    required this.accentColor,
    required this.text,
  });

  final IconData icon;
  final Color accentColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xD9111111),
        borderRadius: BorderRadius.circular(AppRadius.medium),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.normal),
        child: Row(
          children: [
            Icon(icon, color: accentColor),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
