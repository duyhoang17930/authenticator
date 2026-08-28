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
          final dotColor = hasError
              ? AppColors.red
              : isFilled
              ? AppColors.bluePrimary
              : themeColors.surfaceMuted;

          return Padding(
            padding: EdgeInsets.only(right: index == 5 ? 0 : 12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              width: isFilled ? 16 : 14,
              height: isFilled ? 16 : 14,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                boxShadow: isFilled && !hasError
                    ? [
                        BoxShadow(
                          color: AppColors.bluePrimary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : const [],
              ),
            ),
          );
        }),
      ),
    );
  }
}
