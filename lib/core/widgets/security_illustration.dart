import 'dart:ui' as ui;

import 'package:authenticator/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

enum SecurityIllustrationVariant { authenticator, password }

class SecurityIllustration extends StatelessWidget {
  const SecurityIllustration({
    super.key,
    this.size = 300,
    this.variant = SecurityIllustrationVariant.authenticator,
  });

  final double size;
  final SecurityIllustrationVariant variant;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _Ring(size: size * 0.86, color: AppColors.bluePale),
          _Ring(size: size * 0.72, color: const Color(0xFFEAF3FB)),
          _Ring(size: size * 0.58, color: const Color(0xFFDFECFA)),
          Container(
            width: size * 0.34,
            height: size * 0.34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: AppColors.blueGlow,
                  blurRadius: 36,
                  spreadRadius: 6,
                ),
              ],
            ),
          ),
          CustomPaint(
            size: Size.square(size * 0.42),
            painter: _ShieldPainter(variant: variant),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  const _ShieldPainter({required this.variant});

  final SecurityIllustrationVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    final shield = Path()
      ..moveTo(size.width * 0.5, size.height * 0.03)
      ..cubicTo(
        size.width * 0.85,
        size.height * 0.08,
        size.width * 0.93,
        size.height * 0.34,
        size.width * 0.88,
        size.height * 0.58,
      )
      ..cubicTo(
        size.width * 0.83,
        size.height * 0.84,
        size.width * 0.64,
        size.height * 0.97,
        size.width * 0.5,
        size.height,
      )
      ..cubicTo(
        size.width * 0.36,
        size.height * 0.97,
        size.width * 0.17,
        size.height * 0.84,
        size.width * 0.12,
        size.height * 0.58,
      )
      ..cubicTo(
        size.width * 0.07,
        size.height * 0.34,
        size.width * 0.15,
        size.height * 0.08,
        size.width * 0.5,
        size.height * 0.03,
      )
      ..close();

    final glowPaint = Paint()
      ..color = AppColors.blueGlow.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawPath(shield, glowPaint);

    final strokePaint = Paint()
      ..color = const Color(0xFF74B8FB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.035;
    canvas.drawPath(shield, strokePaint);

    final fillPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(size.width * 0.5, 0),
        Offset(size.width * 0.5, size.height),
        const [Color(0xFF2388F9), Color(0xFF5DA7F8)],
      );
    canvas.drawPath(shield, fillPaint);

    switch (variant) {
      case SecurityIllustrationVariant.authenticator:
        _drawAuthenticator(canvas, size);
        return;
      case SecurityIllustrationVariant.password:
        _drawPassword(canvas, size);
        return;
    }
  }

  void _drawAuthenticator(Canvas canvas, Size size) {
    final keyStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.065;
    canvas.drawCircle(
      Offset(size.width * 0.38, size.height * 0.45),
      size.width * 0.1,
      keyStroke,
    );

    final keyFill = Paint()..color = Colors.white;
    final stem = RRect.fromLTRBR(
      size.width * 0.44,
      size.height * 0.41,
      size.width * 0.72,
      size.height * 0.49,
      Radius.circular(size.width * 0.04),
    );
    canvas.drawRRect(stem, keyFill);
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.62,
        size.height * 0.47,
        size.width * 0.045,
        size.height * 0.11,
      ),
      keyFill,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.69,
        size.height * 0.47,
        size.width * 0.045,
        size.height * 0.08,
      ),
      keyFill,
    );

    for (final offset in [0.34, 0.5, 0.66]) {
      canvas.drawCircle(
        Offset(size.width * offset, size.height * 0.68),
        size.width * 0.035,
        keyFill,
      );
    }
  }

  void _drawPassword(Canvas canvas, Size size) {
    final whiteFill = Paint()..color = Colors.white;
    final shacklePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.06;

    final shackle = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.44),
      width: size.width * 0.3,
      height: size.height * 0.28,
    );
    canvas.drawArc(shackle, 3.14, 3.14, false, shacklePaint);

    final body = RRect.fromLTRBR(
      size.width * 0.28,
      size.height * 0.46,
      size.width * 0.72,
      size.height * 0.74,
      Radius.circular(size.width * 0.08),
    );
    canvas.drawRRect(body, whiteFill);

    final keyholePaint = Paint()..color = const Color(0xFF2388F9);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.57),
      size.width * 0.045,
      keyholePaint,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        size.width * 0.475,
        size.height * 0.59,
        size.width * 0.525,
        size.height * 0.67,
        Radius.circular(size.width * 0.025),
      ),
      keyholePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ShieldPainter oldDelegate) {
    return oldDelegate.variant != variant;
  }
}
