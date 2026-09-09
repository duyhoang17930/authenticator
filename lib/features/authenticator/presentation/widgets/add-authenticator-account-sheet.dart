import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:authenticator/core/constants/app_spacing.dart';
import 'package:flutter/material.dart';

Future<void> showAddAuthenticatorAccountSheet(
  BuildContext context, {
  required VoidCallback onScanQrCode,
  required VoidCallback onManualSetup,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.appThemeColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.large),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: context.appThemeColors.separator,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SheetOption(
                    label: 'Scan QR code',
                    icon: Icons.qr_code_scanner_rounded,
                    onTap: () => _closeAndRun(sheetContext, onScanQrCode),
                  ),
                  _SheetOption(
                    label: 'Enter setup key',
                    icon: Icons.keyboard_alt_outlined,
                    onTap: () => _closeAndRun(sheetContext, onManualSetup),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

void _closeAndRun(BuildContext context, VoidCallback action) {
  Navigator.of(context).pop();
  action();
}

class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: context.appThemeColors.textPrimary),
      title: Text(label, style: Theme.of(context).textTheme.titleLarge),
      onTap: onTap,
    );
  }
}
