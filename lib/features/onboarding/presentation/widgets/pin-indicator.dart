import 'package:authenticator/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class PinIndicator extends StatelessWidget {
  const PinIndicator({required this.length, required this.hasError, super.key});

  final int length;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(6, (index) {
        final isFilled = index < length;
        final isError = hasError;

        final dotColor = isError
            ? AppColors.red
            : isFilled
                ? AppColors.bluePrimary
                : AppColors.surfaceMuted;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 7),
          width: isFilled ? 16 : 14,
          height: isFilled ? 16 : 14,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
            boxShadow: isFilled && !isError
                ? [
                    BoxShadow(
                      color: AppColors.bluePrimary.withValues(alpha: 0.35),
                      blurRadius: 8,
                      spreadRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : const [],
          ),
        );
      }),
    );
  }
}
