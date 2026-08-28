import 'package:authenticator/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

abstract final class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: false);
    const themeColors = AppThemeColors(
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

    return _buildTheme(
      base,
      const ColorScheme.light(
        primary: AppColors.blackButton,
        onPrimary: AppColors.white,
        secondary: AppColors.bluePrimary,
        onSecondary: AppColors.white,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.red,
        onError: AppColors.white,
      ),
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      displayColor: AppColors.textPrimary,
      headlineColor: AppColors.textPrimary,
      titleColor: AppColors.textPrimary,
      bodyColor: AppColors.textPrimary,
      secondaryBodyColor: AppColors.textSecondary,
      labelColor: AppColors.white,
      dividerColor: AppColors.separator,
      themeColors: themeColors,
    );
  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: false);
    const themeColors = AppThemeColors(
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

    return _buildTheme(
      base,
      const ColorScheme.dark(
        primary: AppColors.white,
        onPrimary: AppColors.blackButton,
        secondary: AppColors.blueSoft,
        onSecondary: AppColors.blackButton,
        surface: Color(0xFF1B1B1D),
        onSurface: AppColors.white,
        error: AppColors.red,
        onError: AppColors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFF101113),
      canvasColor: const Color(0xFF101113),
      displayColor: AppColors.white,
      headlineColor: AppColors.white,
      titleColor: AppColors.white,
      bodyColor: const Color(0xFFF1F1F1),
      secondaryBodyColor: const Color(0xFFC5C5C7),
      labelColor: AppColors.blackButton,
      dividerColor: const Color(0xFF2C2C2E),
      themeColors: themeColors,
    );
  }

  static ThemeData _buildTheme(
    ThemeData base,
    ColorScheme colorScheme, {
    required Color scaffoldBackgroundColor,
    required Color canvasColor,
    required Color displayColor,
    required Color headlineColor,
    required Color titleColor,
    required Color bodyColor,
    required Color secondaryBodyColor,
    required Color labelColor,
    required Color dividerColor,
    required AppThemeColors themeColors,
  }) {
    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      canvasColor: canvasColor,
      cardColor: themeColors.surface,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      dividerColor: dividerColor,
      extensions: <ThemeExtension<dynamic>>[themeColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackgroundColor,
        foregroundColor: titleColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      dialogTheme: DialogThemeData(backgroundColor: themeColors.surface),
      popupMenuTheme: PopupMenuThemeData(color: themeColors.surface),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
        },
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: colorScheme.surface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: themeColors.surface,
        hintStyle: TextStyle(color: themeColors.textSecondary),
        prefixIconColor: themeColors.textSecondary,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: themeColors.separator),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: AppColors.bluePrimary,
            width: 1.5,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: themeColors.separator),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: themeColors.surfaceMuted,
          disabledForegroundColor: themeColors.textSecondary,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colorScheme.secondary),
      ),
      textTheme: base.textTheme.copyWith(
        displayLarge: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          color: displayColor,
          height: 1.1,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: headlineColor,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: titleColor,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: bodyColor, height: 1.45),
        bodyMedium: TextStyle(
          fontSize: 15,
          color: secondaryBodyColor,
          height: 1.45,
        ),
        labelLarge: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: labelColor,
        ),
      ),
    );
  }
}
