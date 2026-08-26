import 'package:flutter/services.dart';

class AppIconService {
  static const _channel = MethodChannel('app.authenticator/icon');

  Future<bool> supportsAlternateIcons() async {
    try {
      final value = await _channel.invokeMethod<bool>('supportsAlternateIcons');
      return value ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<String?> getAlternateIconName() async {
    try {
      return await _channel.invokeMethod<String>('getAlternateIconName');
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> setAlternateIconName(String? iconName) async {
    try {
      await _channel.invokeMethod<void>('setAlternateIconName', {
        'iconName': iconName,
      });
    } on MissingPluginException {
      if (iconName != null) rethrow;
    }
  }
}
