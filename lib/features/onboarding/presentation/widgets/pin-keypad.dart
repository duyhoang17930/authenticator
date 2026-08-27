import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:flutter/material.dart';

class PinKeypad extends StatelessWidget {
  const PinKeypad({
    required this.onDigit,
    required this.onBackspace,
    required this.enabled,
    super.key,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Column(
      children: [
        for (final row in rows) ...[
          _PinKeypadRow(
            children: row
                .map(
                  (digit) => _PinDigitButton(
                    label: digit,
                    enabled: enabled,
                    onTap: () => onDigit(digit),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
        ],
        _PinKeypadRow(
          children: [
            const SizedBox(width: 88, height: 58),
            _PinDigitButton(
              label: '0',
              enabled: enabled,
              onTap: () => onDigit('0'),
            ),
            IconButton(
              onPressed: enabled ? onBackspace : null,
              icon: const Icon(Icons.backspace_outlined),
              iconSize: 24,
              color: themeColors.textPrimary,
            ),
          ],
        ),
      ],
    );
  }
}

class _PinKeypadRow extends StatelessWidget {
  const _PinKeypadRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          children[i],
          if (i != children.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }
}

class _PinDigitButton extends StatelessWidget {
  const _PinDigitButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return SizedBox(
      width: 88,
      height: 58,
      child: FilledButton(
        onPressed: enabled ? onTap : null,
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: themeColors.surface,
          disabledBackgroundColor: themeColors.surface,
          foregroundColor: themeColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          shadowColor: const Color(0x0A000000),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28),
        ),
      ),
    );
  }
}
