import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:flutter/material.dart';

class PinIndicator extends StatelessWidget {
  const PinIndicator({required this.length, required this.hasError, super.key});

  final int length;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: themeColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(6, (index) {
          final isFilled = index < length;
          return Padding(
            padding: EdgeInsets.only(right: index == 5 ? 0 : 12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: isFilled
                    ? (hasError ? AppColors.red : themeColors.textPrimary)
                    : themeColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
            ),
          );
        }),
      ),
    );
  }
}
