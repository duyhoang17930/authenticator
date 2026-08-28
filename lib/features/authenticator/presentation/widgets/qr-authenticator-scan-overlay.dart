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
    required this.onManualEntry,
    super.key,
    this.isImporting = false,
    this.message,
  });

  final MobileScannerController controller;
  final Rect scanWindow;
  final Future<void> Function() onPickPhoto;
  final Future<void> Function() onPickFile;
  final VoidCallback onManualEntry;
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
          top: scanWindow.top - 100,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message != null) ...[
                _OverlayNotice(
                  icon: Icons.info_outline_rounded,
                  accentColor: AppColors.red,
                  text: message!,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const _OverlayNotice(
                icon: Icons.qr_code_2_rounded,
                accentColor: AppColors.bluePrimary,
                text:
                    'Scan an otpauth QR code or import one from a photo or file.',
              ),
            ],
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            color: AppColors.surface,
            padding: EdgeInsets.only(
              top: 24,
              bottom: MediaQuery.paddingOf(context).bottom + 24,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BottomActionButton(
                  icon: Icons.photo_library_outlined,
                  label: 'Photo',
                  isBusy: isImporting,
                  onTap: isImporting
                      ? null
                      : () {
                          onPickPhoto();
                        },
                ),
                _BottomActionButton(
                  icon: Icons.edit_outlined,
                  label: 'Enter manually',
                  onTap: isImporting ? null : onManualEntry,
                ),
                _BottomActionButton(
                  icon: Icons.insert_drive_file_outlined,
                  label: 'File',
                  isBusy: isImporting,
                  onTap: isImporting
                      ? null
                      : () {
                          onPickFile();
                        },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomActionButton extends StatelessWidget {
  const _BottomActionButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.isBusy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: isEnabled ? 1 : 0.5,
        child: SizedBox(
          width: 88,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.separator, width: 1.5),
                  color: AppColors.surface,
                ),
                child: isBusy
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.orange,
                          ),
                        ),
                      )
                    : Icon(icon, color: AppColors.orange, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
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
