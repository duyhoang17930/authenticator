import 'dart:async';

import 'package:authenticator/bootstrap.dart';
import 'package:authenticator/core/theme/app_theme.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:flutter/material.dart';

class AuthenticatorApp extends StatefulWidget {
  const AuthenticatorApp({super.key});

  @override
  State<AuthenticatorApp> createState() => _AuthenticatorAppState();
}

class _AuthenticatorAppState extends State<AuthenticatorApp> {
  final SettingsLocalStore _settingsStore = SettingsLocalStore();

  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    unawaited(_loadThemeMode());
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Authenticator',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: AppBootstrap(
        themeMode: _themeMode,
        onThemeModeChanged: _updateThemeMode,
      ),
    );
  }

  Future<void> _loadThemeMode() async {
    final themeMode = await _settingsStore.getThemeMode();
    if (!mounted) return;

    setState(() {
      _themeMode = themeMode;
    });
  }

  Future<void> _updateThemeMode(ThemeMode mode) async {
    setState(() {
      _themeMode = mode;
    });
    await _settingsStore.setThemeMode(mode);
  }
}
