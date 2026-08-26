import 'package:shared_preferences/shared_preferences.dart';

class OnboardingLocalStore {
  static const _onboardingCompletedKey = 'onboarding_completed';
  static const _biometricsEnabledKey = 'biometrics_enabled';

  Future<bool> isOnboardingCompleted() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_onboardingCompletedKey) ?? false;
  }

  Future<void> setOnboardingCompleted(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingCompletedKey, value);
  }

  Future<bool> isBiometricsEnabled() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_biometricsEnabledKey) ?? false;
  }

  Future<void> setBiometricsEnabled(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_biometricsEnabledKey, value);
  }
}
