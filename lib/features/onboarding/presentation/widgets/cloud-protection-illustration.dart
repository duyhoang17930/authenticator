import 'package:authenticator/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class CloudProtectionIllustration extends StatelessWidget {
  const CloudProtectionIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    const orbitIcons = [
      Icons.g_mobiledata_rounded,
      Icons.business_center_rounded,
      Icons.camera_alt_rounded,
      Icons.inventory_2_rounded,
      Icons.forum_rounded,
      Icons.code_rounded,
      Icons.chat_bubble_rounded,
    ];

    return SizedBox(
      width: 320,
      height: 320,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.blueGlow, width: 2),
            ),
          ),
          for (var i = 0; i < orbitIcons.length; i++)
            Positioned(
              left: 130 + 102 * _unitOffset(i, orbitIcons.length).dx,
              top: 130 + 102 * _unitOffset(i, orbitIcons.length).dy,
              child: _OrbitIcon(icon: orbitIcons[i]),
            ),
          Container(
            width: 170,
            height: 128,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF82C3FB), Color(0xFF2E8CF8)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(72),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.blueGlow,
                  blurRadius: 36,
                  spreadRadius: 8,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 42,
            ),
          ),
          const Positioned(
            top: 92,
            left: 84,
            child: _AccentBadge(
              icon: Icons.shield_rounded,
              color: AppColors.bluePrimary,
            ),
          ),
          const Positioned(
            right: 74,
            bottom: 96,
            child: _AccentBadge(
              icon: Icons.key_rounded,
              color: AppColors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Offset _unitOffset(int index, int total) {
    final angle = (index / total) * 6.283185307179586;
    return Offset.fromDirection(angle, 1);
  }
}

class _OrbitIcon extends StatelessWidget {
  const _OrbitIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: context.appThemeColors.surface,
        shape: BoxShape.circle,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Icon(icon, color: context.appThemeColors.textPrimary, size: 20),
    );
  }
}

class _AccentBadge extends StatelessWidget {
  const _AccentBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}
