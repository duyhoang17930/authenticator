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
    required this.onDismissTip,
    required this.onDismissTipForever,
    super.key,
    this.isImporting = false,
    this.message,
    this.showTip = false,
  });

  final MobileScannerController controller;
  final Rect scanWindow;
  final Future<void> Function() onPickPhoto;
  final Future<void> Function() onPickFile;
  final VoidCallback onManualEntry;
  final VoidCallback onDismissTip;
  final VoidCallback onDismissTipForever;
  final bool isImporting;
  final String? message;
  final bool showTip;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Camera dim overlay with scan window cutout
        Positioned.fill(
          child: ScanWindowOverlay(
            controller: controller,
            scanWindow: scanWindow,
            borderColor: AppColors.bluePrimary,
            borderRadius: BorderRadius.circular(AppRadius.card),
            borderWidth: 3,
            color: const Color(0xB0000000),
          ),
        ),

        // Tip banner — anchored at top of the overlay (just below AppBar)
        if (showTip)
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: 8,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: showTip ? 1.0 : 0.0,
              child: _ScanTipBanner(
                onDismiss: onDismissTip,
                onDismissTipForever: onDismissTipForever,
              ),
            ),
          ),

        // Hint notice above scan window
        Positioned(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: scanWindow.top - 72,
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
                text: 'Point at an otpauth QR code to add your account.',
              ),
            ],
          ),
        ),

        // Compact bottom action bar
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _CompactBottomBar(
            isImporting: isImporting,
            onPickPhoto: onPickPhoto,
            onPickFile: onPickFile,
            onManualEntry: onManualEntry,
          ),
        ),
      ],
    );
  }
}

// ─── Scan tip banner ─────────────────────────────────────────────────────────

class _ScanTipBanner extends StatelessWidget {
  const _ScanTipBanner({
    required this.onDismiss,
    required this.onDismissTipForever,
  });

  final VoidCallback onDismiss;
  final VoidCallback onDismissTipForever;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 14),
      decoration: BoxDecoration(
        color: AppColors.bluePrimary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                const Text(
                  'First time here?',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                // Body with bold "How to use" link
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                    children: [
                      const TextSpan(
                        text: 'Having trouble adding your account?\nTap ',
                      ),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.baseline,
                        baseline: TextBaseline.alphabetic,
                        child: GestureDetector(
                          onTap: onDismissTipForever,
                          child: const Text(
                            'How to use',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.white,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ),
                      const TextSpan(text: ' for help'),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: onDismissTipForever,
                  child: const Text(
                    "Don't show again",
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                      decoration: TextDecoration.underline,
                      decorationColor: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Close button
          GestureDetector(
            onTap: onDismiss,
            child: const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Compact bottom bar ──────────────────────────────────────────────────────

class _CompactBottomBar extends StatelessWidget {
  const _CompactBottomBar({
    required this.isImporting,
    required this.onPickPhoto,
    required this.onPickFile,
    required this.onManualEntry,
  });

  final bool isImporting;
  final Future<void> Function() onPickPhoto;
  final Future<void> Function() onPickFile;
  final VoidCallback onManualEntry;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final surface = Theme.of(context).colorScheme.surface;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPad + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 20),

          // Horizontal compact buttons row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CompactActionButton(
                icon: Icons.photo_library_outlined,
                iconColor: AppColors.green,
                label: 'Photo',
                isBusy: isImporting,
                onTap: isImporting ? null : () => onPickPhoto(),
              ),
              _CompactActionButton(
                icon: Icons.edit_outlined,
                iconColor: AppColors.orange,
                label: 'Manual',
                onTap: isImporting ? null : onManualEntry,
              ),
              _CompactActionButton(
                icon: Icons.insert_drive_file_outlined,
                iconColor: AppColors.bluePrimary,
                label: 'File',
                isBusy: isImporting,
                onTap: isImporting ? null : () => onPickFile(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactActionButton extends StatelessWidget {
  const _CompactActionButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    this.onTap,
    this.isBusy = false,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback? onTap;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null && !isBusy;

    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.4,
        child: SizedBox(
          width: 88,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Colored icon tile — Settings style
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: iconColor.withValues(alpha: 0.25),
                    width: 1,
                  ),
                ),
                child: isBusy
                    ? Padding(
                        padding: const EdgeInsets.all(14),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(iconColor),
                        ),
                      )
                    : Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 12,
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

// ─── Overlay notice (above scan window) ─────────────────────────────────────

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
        border: Border.all(color: accentColor.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Icon(icon, color: accentColor, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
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
