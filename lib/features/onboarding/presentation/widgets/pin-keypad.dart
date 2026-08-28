import 'package:authenticator/core/constants/app_colors.dart';
import 'package:authenticator/core/constants/app_radius.dart';
import 'package:flutter/material.dart';

class PinKeypad extends StatelessWidget {
  const PinKeypad({
    required this.onDigit,
    required this.onBackspace,
    required this.enabled,
    this.buttonSize = _defaultButtonSize,
    this.gap = _defaultGap,
    super.key,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final bool enabled;
  final double buttonSize;
  final double gap;

  static const _defaultButtonSize = 76.0;
  static const _defaultGap = 16.0;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in rows) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < row.length; i++) ...[
                _DigitButton(
                  label: row[i],
                  enabled: enabled,
                  size: buttonSize,
                  onTap: () => onDigit(row[i]),
                ),
                if (i < row.length - 1) SizedBox(width: gap),
              ],
            ],
          ),
          SizedBox(height: gap),
        ],
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: buttonSize, height: buttonSize),
            SizedBox(width: gap),
            _DigitButton(
              label: '0',
              enabled: enabled,
              size: buttonSize,
              onTap: () => onDigit('0'),
            ),
            SizedBox(width: gap),
            SizedBox(
              width: buttonSize,
              height: buttonSize,
              child: Center(
                child: _BackspaceButton(
                  enabled: enabled,
                  onTap: onBackspace,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DigitButton extends StatelessWidget {
  const _DigitButton({
    required this.label,
    required this.enabled,
    required this.size,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: themeColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          onTap: enabled ? onTap : null,
          child: Center(
            child: Text(
              label,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: enabled
                    ? themeColors.textPrimary
                    : themeColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackspaceButton extends StatelessWidget {
  const _BackspaceButton({required this.enabled, required this.onTap});

  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;

    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Icon(
            Icons.backspace_outlined,
            size: 24,
            color: enabled ? themeColors.textPrimary : themeColors.textMuted,
          ),
        ),
      ),
    );
  }
}
