import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:authenticator/features/authenticator/data/authenticator-repository.dart';
import 'package:authenticator/features/onboarding/data/onboarding-local-store.dart';
import 'package:authenticator/features/passwords/data/password-repository.dart';
import 'package:authenticator/features/settings/data/vault_snapshot_service.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:cryptography/cryptography.dart';

class VaultBackupService {
  VaultBackupService({
    AuthenticatorRepository? authenticatorRepository,
    PasswordRepository? passwordRepository,
    SettingsLocalStore? settingsStore,
    OnboardingLocalStore? onboardingStore,
    PinVerifierService? pinVerifierService,
    VaultSnapshotService? snapshotService,
  }) : _snapshotService =
           snapshotService ??
           VaultSnapshotService(
             authenticatorRepository: authenticatorRepository,
             passwordRepository: passwordRepository,
             settingsStore: settingsStore,
             onboardingStore: onboardingStore,
             pinVerifierService:
                 pinVerifierService ??
                 PinVerifierService(const FlutterSecureStorageService()),
           );

  static const _backupVersion = 1;
  static const _pbkdf2Iterations = 120000;

  final VaultSnapshotService _snapshotService;

  Cipher get _cipher => AesGcm.with256bits();

  Pbkdf2 get _pbkdf2 => Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: _pbkdf2Iterations,
    bits: 256,
  );

  Future<String> exportBackup({required String passphrase}) async {
    final trimmedPassphrase = passphrase.trim();
    if (trimmedPassphrase.isEmpty) {
      throw const VaultBackupException(
        'Enter a passphrase to create a backup.',
      );
    }

    final payload = await _snapshotService.exportSnapshotJson();

    final salt = _randomBytes(16);
    final nonce = _randomBytes(12);
    final secretKey = await _deriveSecretKey(trimmedPassphrase, salt);
    final secretBox = await _cipher.encrypt(
      utf8.encode(payload),
      secretKey: secretKey,
      nonce: nonce,
    );

    return jsonEncode({
      'version': _backupVersion,
      'salt': base64Encode(salt),
      'nonce': base64Encode(secretBox.nonce),
      'cipherText': base64Encode(secretBox.cipherText),
      'mac': base64Encode(secretBox.mac.bytes),
    });
  }

  Future<VaultRestoreResult> restoreBackup({
    required String backupCode,
    required String passphrase,
  }) async {
    final trimmedBackupCode = backupCode.trim();
    final trimmedPassphrase = passphrase.trim();
    if (trimmedBackupCode.isEmpty) {
      throw const VaultBackupException('Paste a backup before restoring.');
    }
    if (trimmedPassphrase.isEmpty) {
      throw const VaultBackupException('Enter the backup passphrase.');
    }

    try {
      final envelope = Map<String, dynamic>.from(
        jsonDecode(trimmedBackupCode) as Map,
      );
      if ((envelope['version'] as int? ?? 0) != _backupVersion) {
        throw const VaultBackupException(
          'This backup version is not supported.',
        );
      }

      final salt = base64Decode(envelope['salt'] as String? ?? '');
      final nonce = base64Decode(envelope['nonce'] as String? ?? '');
      final cipherText = base64Decode(envelope['cipherText'] as String? ?? '');
      final mac = base64Decode(envelope['mac'] as String? ?? '');
      final secretKey = await _deriveSecretKey(trimmedPassphrase, salt);
      final decrypted = await _cipher.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: Mac(mac)),
        secretKey: secretKey,
      );
      final payload = utf8.decode(decrypted);
      return _snapshotService.restoreSnapshotJson(payload);
    } on SecretBoxAuthenticationError {
      throw const VaultBackupException('The backup passphrase is incorrect.');
    } on FormatException {
      throw const VaultBackupException('This backup is not valid JSON.');
    } on VaultSnapshotException catch (error) {
      throw VaultBackupException(error.message);
    } on VaultBackupException {
      rethrow;
    } catch (_) {
      throw const VaultBackupException(
        'The backup could not be restored on this device.',
      );
    }
  }

  Future<SecretKey> _deriveSecretKey(String passphrase, Uint8List salt) async {
    return _pbkdf2.deriveKeyFromPassword(password: passphrase, nonce: salt);
  }

  Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }
}

class VaultBackupException implements Exception {
  const VaultBackupException(this.message);

  final String message;

  @override
  String toString() => message;
}
