import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsLocalStore {
  static const _themeModeKey = 'settings_theme_mode';
  static const _appleWatchEnabledKey = 'settings_apple_watch_enabled';
  static const _autoLockSecondsKey = 'settings_auto_lock_seconds';
  static const _otpClipboardTimeoutSecondsKey =
      'settings_otp_clipboard_timeout_seconds';
  static const _passwordClipboardTimeoutSecondsKey =
      'settings_password_clipboard_timeout_seconds';
  static const _selectedAppIconKey = 'settings_selected_app_icon';

  Future<ThemeMode> getThemeMode() async {
    final preferences = await SharedPreferences.getInstance();
    return switch (preferences.getString(_themeModeKey)) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _themeModeKey,
      SettingsSnapshot.themeModeId(mode),
    );
  }

  Future<bool> isAppleWatchEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_appleWatchEnabledKey) ?? false;
  }

  Future<void> setAppleWatchEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_appleWatchEnabledKey, value);
  }

  Future<Duration> getAutoLockTimeout() async {
    final preferences = await SharedPreferences.getInstance();
    final seconds = preferences.getInt(_autoLockSecondsKey) ?? 30;
    return Duration(seconds: seconds);
  }

  Future<void> setAutoLockTimeout(Duration value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_autoLockSecondsKey, value.inSeconds);
  }

  Future<Duration> getOtpClipboardTimeout() async {
    final preferences = await SharedPreferences.getInstance();
    final seconds = preferences.getInt(_otpClipboardTimeoutSecondsKey) ?? 30;
    return Duration(seconds: seconds);
  }

  Future<void> setOtpClipboardTimeout(Duration value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_otpClipboardTimeoutSecondsKey, value.inSeconds);
  }

  Future<Duration> getPasswordClipboardTimeout() async {
    final preferences = await SharedPreferences.getInstance();
    final seconds =
        preferences.getInt(_passwordClipboardTimeoutSecondsKey) ?? 60;
    return Duration(seconds: seconds);
  }

  Future<void> setPasswordClipboardTimeout(Duration value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(
      _passwordClipboardTimeoutSecondsKey,
      value.inSeconds,
    );
  }

  Future<String> getSelectedAppIconId() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_selectedAppIconKey) ?? 'default';
  }

  Future<void> setSelectedAppIconId(String value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_selectedAppIconKey, value);
  }

  Future<SettingsSnapshot> getSnapshot() async {
    return SettingsSnapshot(
      themeMode: await getThemeMode(),
      appleWatchEnabled: await isAppleWatchEnabled(),
      autoLockTimeout: await getAutoLockTimeout(),
      otpClipboardTimeout: await getOtpClipboardTimeout(),
      passwordClipboardTimeout: await getPasswordClipboardTimeout(),
      selectedAppIconId: await getSelectedAppIconId(),
    );
  }

  Future<void> restoreSnapshot(SettingsSnapshot snapshot) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _themeModeKey,
      SettingsSnapshot.themeModeId(snapshot.themeMode),
    );
    await preferences.setBool(
      _appleWatchEnabledKey,
      snapshot.appleWatchEnabled,
    );
    await preferences.setInt(
      _autoLockSecondsKey,
      snapshot.autoLockTimeout.inSeconds,
    );
    await preferences.setInt(
      _otpClipboardTimeoutSecondsKey,
      snapshot.otpClipboardTimeout.inSeconds,
    );
    await preferences.setInt(
      _passwordClipboardTimeoutSecondsKey,
      snapshot.passwordClipboardTimeout.inSeconds,
    );
    await preferences.setString(
      _selectedAppIconKey,
      snapshot.selectedAppIconId,
    );
  }
}

class SettingsSnapshot {
  const SettingsSnapshot({
    required this.themeMode,
    required this.appleWatchEnabled,
    required this.autoLockTimeout,
    required this.otpClipboardTimeout,
    required this.passwordClipboardTimeout,
    required this.selectedAppIconId,
  });

  final ThemeMode themeMode;
  final bool appleWatchEnabled;
  final Duration autoLockTimeout;
  final Duration otpClipboardTimeout;
  final Duration passwordClipboardTimeout;
  final String selectedAppIconId;

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeModeId(themeMode),
      'appleWatchEnabled': appleWatchEnabled,
      'autoLockSeconds': autoLockTimeout.inSeconds,
      'otpClipboardTimeoutSeconds': otpClipboardTimeout.inSeconds,
      'passwordClipboardTimeoutSeconds': passwordClipboardTimeout.inSeconds,
      'selectedAppIconId': selectedAppIconId,
    };
  }

  factory SettingsSnapshot.fromJson(Map<String, dynamic> json) {
    return SettingsSnapshot(
      themeMode: switch (json['themeMode'] as String? ?? 'light') {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      },
      appleWatchEnabled: json['appleWatchEnabled'] as bool? ?? false,
      autoLockTimeout: Duration(seconds: json['autoLockSeconds'] as int? ?? 30),
      otpClipboardTimeout: Duration(
        seconds: json['otpClipboardTimeoutSeconds'] as int? ?? 30,
      ),
      passwordClipboardTimeout: Duration(
        seconds: json['passwordClipboardTimeoutSeconds'] as int? ?? 60,
      ),
      selectedAppIconId: json['selectedAppIconId'] as String? ?? 'default',
    );
  }

  static String themeModeId(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
  }
}
