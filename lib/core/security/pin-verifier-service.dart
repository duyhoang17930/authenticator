import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:cryptography/cryptography.dart';

class PinVerifierService {
  PinVerifierService(this._secureStorage);

  static const _pinHashKey = 'app_pin_hash';
  static const _pinSaltKey = 'app_pin_salt';
  static const _pinIterations = 120000;

  final SecureStorageService _secureStorage;

  Pbkdf2 get _pbkdf2 => Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _pinIterations,
    bits: 256,
  );

  Future<bool> hasPin() async {
    final hash = await _secureStorage.read(_pinHashKey);
    final salt = await _secureStorage.read(_pinSaltKey);
    return hash != null && salt != null;
  }

  Future<void> savePin(String pin) async {
    final random = Random.secure();
    final salt = Uint8List.fromList(
      List<int>.generate(16, (_) => random.nextInt(256)),
    );
    final verifier = await _derivePin(pin, salt);

    await _secureStorage.write(key: _pinSaltKey, value: base64Encode(salt));
    await _secureStorage.write(key: _pinHashKey, value: base64Encode(verifier));
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _readStoredVerifier();
    if (stored == null) return false;

    final derived = await _derivePin(pin, stored.salt);
    return _constantTimeEquals(derived, stored.hash);
  }

  Future<void> clearPin() async {
    await _secureStorage.delete(_pinHashKey);
    await _secureStorage.delete(_pinSaltKey);
  }

  Future<PinVerifierSnapshot?> getSnapshot() async {
    final hash = await _secureStorage.read(_pinHashKey);
    final salt = await _secureStorage.read(_pinSaltKey);
    if (hash == null || salt == null) return null;

    return PinVerifierSnapshot(hash: hash, salt: salt);
  }

  Future<void> restoreSnapshot(PinVerifierSnapshot? snapshot) async {
    if (snapshot == null) {
      await clearPin();
      return;
    }

    await _secureStorage.write(key: _pinHashKey, value: snapshot.hash);
    await _secureStorage.write(key: _pinSaltKey, value: snapshot.salt);
  }

  Future<_StoredPinVerifier?> _readStoredVerifier() async {
    final hash = await _secureStorage.read(_pinHashKey);
    final salt = await _secureStorage.read(_pinSaltKey);
    if (hash == null || salt == null) return null;

    try {
      return _StoredPinVerifier(
        hash: Uint8List.fromList(base64Decode(hash)),
        salt: Uint8List.fromList(base64Decode(salt)),
      );
    } catch (_) {
      return null;
    }
  }

  Future<Uint8List> _derivePin(String pin, Uint8List salt) async {
    final key = await _pbkdf2.deriveKeyFromPassword(password: pin, nonce: salt);

    return Uint8List.fromList(await key.extractBytes());
  }

  bool _constantTimeEquals(Uint8List left, Uint8List right) {
    if (left.length != right.length) return false;

    var difference = 0;
    for (var index = 0; index < left.length; index++) {
      difference |= left[index] ^ right[index];
    }
    return difference == 0;
  }
}

class _StoredPinVerifier {
  const _StoredPinVerifier({required this.hash, required this.salt});

  final Uint8List hash;
  final Uint8List salt;
}

class PinVerifierSnapshot {
  const PinVerifierSnapshot({required this.hash, required this.salt});

  final String hash;
  final String salt;

  Map<String, dynamic> toJson() {
    return {'hash': hash, 'salt': salt};
  }

  factory PinVerifierSnapshot.fromJson(Map<String, dynamic> json) {
    return PinVerifierSnapshot(
      hash: json['hash'] as String? ?? '',
      salt: json['salt'] as String? ?? '',
    );
  }
}
