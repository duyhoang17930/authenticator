import 'package:authenticator/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class FaceIdIllustration extends StatelessWidget {
  const FaceIdIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 180,
            height: 220,
            decoration: BoxDecoration(
              color: AppColors.bluePale,
              borderRadius: BorderRadius.circular(90),
            ),
          ),
          Container(
            width: 180,
            height: 220,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.bluePrimary, width: 3),
              borderRadius: BorderRadius.circular(36),
            ),
          ),
          Container(
            width: 138,
            height: 168,
            decoration: BoxDecoration(
              color: AppColors.blueSoft.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(72),
            ),
          ),
          const Positioned(top: 74, child: _FacePoint()),
          const Positioned(left: 104, top: 122, child: _FacePoint()),
          const Positioned(right: 104, top: 122, child: _FacePoint()),
          Positioned(
            top: 148,
            child: Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: AppColors.bluePrimary, width: 3),
                  right: BorderSide(color: AppColors.bluePrimary, width: 3),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 84,
            child: Container(
              width: 64,
              height: 28,
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.bluePrimary, width: 3),
                ),
              ),
            ),
          ),
          const Positioned(
            top: 48,
            left: 52,
            child: _FrameCorner(alignment: Alignment.topLeft),
          ),
          const Positioned(
            top: 48,
            right: 52,
            child: _FrameCorner(alignment: Alignment.topRight),
          ),
          const Positioned(
            bottom: 48,
            left: 52,
            child: _FrameCorner(alignment: Alignment.bottomLeft),
          ),
          const Positioned(
            bottom: 48,
            right: 52,
            child: _FrameCorner(alignment: Alignment.bottomRight),
          ),
        ],
      ),
    );
  }
}

class _FacePoint extends StatelessWidget {
  const _FacePoint();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: const BoxDecoration(
        color: AppColors.bluePrimary,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _FrameCorner extends StatelessWidget {
  const _FrameCorner({required this.alignment});

  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 34,
      child: CustomPaint(painter: _FrameCornerPainter(alignment)),
    );
  }
}

class _FrameCornerPainter extends CustomPainter {
  const _FrameCornerPainter(this.alignment);

  final Alignment alignment;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.bluePrimary
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    if (alignment == Alignment.topLeft) {
      path
        ..moveTo(size.width, 2)
        ..lineTo(8, 2)
        ..lineTo(2, 8);
    } else if (alignment == Alignment.topRight) {
      path
        ..moveTo(0, 2)
        ..lineTo(size.width - 8, 2)
        ..lineTo(size.width - 2, 8);
    } else if (alignment == Alignment.bottomLeft) {
      path
        ..moveTo(2, size.height - 8)
        ..lineTo(2, size.height - 2)
        ..lineTo(size.width, size.height - 2);
    } else {
      path
        ..moveTo(0, size.height - 2)
        ..lineTo(size.width - 2, size.height - 2)
        ..lineTo(size.width - 2, size.height - 8);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FrameCornerPainter oldDelegate) {
    return oldDelegate.alignment != alignment;
  }
}
