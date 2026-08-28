import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:flutter/material.dart';

class PinIndicator extends StatelessWidget {
  const PinIndicator({
    required this.length,
    required this.hasError,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
    this.spacing = 12,
    this.filledSize = 16,
    this.idleSize = 14,
    super.key,
  });

  final int length;
  final bool hasError;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final double filledSize;
  final double idleSize;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return Container(
      padding: padding,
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
            padding: EdgeInsets.only(right: index == 5 ? 0 : spacing),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              width: isFilled ? filledSize : idleSize,
              height: isFilled ? filledSize : idleSize,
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
