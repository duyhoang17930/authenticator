import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFFF9F9F9);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSoft = Color(0xFFF2F2F2);
  static const surfaceMuted = Color(0xFFECECEC);
  static const textPrimary = Color(0xFF101010);
  static const textSecondary = Color(0xFF929292);
  static const textMuted = Color(0xFFB9B9B9);
  static const separator = Color(0xFFE5E5E5);
  static const blackButton = Color(0xFF0D0D0D);
  static const white = Color(0xFFFFFFFF);
  static const iosBlue = Color(0xFF258CF4);
  static const bluePrimary = Color(0xFF2E8CF8);
  static const blueSoft = Color(0xFF8EC5FA);
  static const bluePale = Color(0xFFEAF4FD);
  static const blueGlow = Color(0xFFD9EBFC);
  static const green = Color(0xFF20D76E);
  static const yellow = Color(0xFFFFC94D);
  static const orange = Color(0xFFFF913A);
  static const turquoise = Color(0xFF28C7C2);
  static const red = Color(0xFFFF3B30);
  static const inactive = Color(0xFFA7A7A7);
}

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.background,
    required this.surface,
    required this.surfaceSoft,
    required this.surfaceMuted,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.separator,
    required this.inactive,
  });

  final Color background;
  final Color surface;
  final Color surfaceSoft;
  final Color surfaceMuted;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color separator;
  final Color inactive;

  static const light = AppThemeColors(
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceSoft: AppColors.surfaceSoft,
    surfaceMuted: AppColors.surfaceMuted,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    separator: AppColors.separator,
    inactive: AppColors.inactive,
  );

  static const dark = AppThemeColors(
    background: Color(0xFF101113),
    surface: Color(0xFF1B1B1D),
    surfaceSoft: Color(0xFF242428),
    surfaceMuted: Color(0xFF2C2C2E),
    textPrimary: AppColors.white,
    textSecondary: Color(0xFFC5C5C7),
    textMuted: Color(0xFF9A9AA0),
    separator: Color(0xFF2C2C2E),
    inactive: Color(0xFF6F6F76),
  );

  @override
  AppThemeColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceSoft,
    Color? surfaceMuted,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? separator,
    Color? inactive,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSoft: surfaceSoft ?? this.surfaceSoft,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      separator: separator ?? this.separator,
      inactive: inactive ?? this.inactive,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) {
      return this;
    }

    return AppThemeColors(
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceSoft: Color.lerp(surfaceSoft, other.surfaceSoft, t) ?? surfaceSoft,
      surfaceMuted:
          Color.lerp(surfaceMuted, other.surfaceMuted, t) ?? surfaceMuted,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      separator: Color.lerp(separator, other.separator, t) ?? separator,
      inactive: Color.lerp(inactive, other.inactive, t) ?? inactive,
    );
  }
}

extension AppThemeColorsContext on BuildContext {
  AppThemeColors get appThemeColors {
    final theme = Theme.of(this);
    return theme.extension<AppThemeColors>() ??
        (theme.brightness == Brightness.dark
            ? AppThemeColors.dark
            : AppThemeColors.light);
  }
}
