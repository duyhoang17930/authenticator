import 'package:local_auth/local_auth.dart';

class BiometricAuthService {
  BiometricAuthService([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// Returns true when the device has biometrics enrolled and the hardware
  /// is available (fingerprint sensor, Face ID, etc.).
  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      return canCheck && isDeviceSupported;
    } catch (_) {
      return false;
    }
  }

  /// Prompts the OS biometric dialog and returns whether the user passed.
  /// Returns false on any error (sensor unavailable, user cancelled, etc.).
  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Unlock Authenticator',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
