import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:authenticator/features/authenticator/data/authenticator-repository.dart';
import 'package:authenticator/features/onboarding/data/onboarding-local-store.dart';
import 'package:authenticator/features/passwords/data/password-repository.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:cryptography/cryptography.dart';

class VaultBackupService {
  VaultBackupService({
    AuthenticatorRepository? authenticatorRepository,
    PasswordRepository? passwordRepository,
    SettingsLocalStore? settingsStore,
    OnboardingLocalStore? onboardingStore,
    PinVerifierService? pinVerifierService,
  }) : _authenticatorRepository =
           authenticatorRepository ?? LocalAuthenticatorRepository(),
       _passwordRepository = passwordRepository ?? LocalPasswordRepository(),
       _settingsStore = settingsStore ?? SettingsLocalStore(),
       _onboardingStore = onboardingStore ?? OnboardingLocalStore(),
       _pinVerifierService =
           pinVerifierService ??
           PinVerifierService(const FlutterSecureStorageService());

  static const _backupVersion = 1;
  static const _pbkdf2Iterations = 120000;

  final AuthenticatorRepository _authenticatorRepository;
  final PasswordRepository _passwordRepository;
  final SettingsLocalStore _settingsStore;
  final OnboardingLocalStore _onboardingStore;
  final PinVerifierService _pinVerifierService;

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

    final accounts = await _authenticatorRepository.getAccounts();
    final passwordEntries = await _passwordRepository.getEntries();
    final settings = await _settingsStore.getSnapshot();
    final biometricsEnabled = await _onboardingStore.isBiometricsEnabled();
    final pinSnapshot = await _pinVerifierService.getSnapshot();

    final payload = jsonEncode({
      'version': _backupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'accounts': accounts.map((account) => account.toJson()).toList(),
      'passwordEntries': passwordEntries
          .map((entry) => entry.toJson())
          .toList(),
      'settings': settings.toJson(),
      'biometricsEnabled': biometricsEnabled,
      'pin': pinSnapshot?.toJson(),
    });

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
      final payload = Map<String, dynamic>.from(
        jsonDecode(utf8.decode(decrypted)) as Map,
      );

      final accounts = (payload['accounts'] as List<dynamic>? ?? const [])
          .map(
            (item) => AuthenticatorAccountDraft.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
      final passwordEntries =
          (payload['passwordEntries'] as List<dynamic>? ?? const [])
              .map(
                (item) => PasswordEntryDraft.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList();
      final settings = SettingsSnapshot.fromJson(
        Map<String, dynamic>.from(payload['settings'] as Map? ?? const {}),
      );
      final biometricsEnabled = payload['biometricsEnabled'] as bool? ?? false;
      final pinPayload = payload['pin'] as Map?;
      final pinSnapshot = pinPayload == null
          ? null
          : PinVerifierSnapshot.fromJson(Map<String, dynamic>.from(pinPayload));

      await _authenticatorRepository.saveAccounts(accounts);
      await _passwordRepository.saveEntries(passwordEntries);
      await _settingsStore.restoreSnapshot(settings);
      await _onboardingStore.setBiometricsEnabled(biometricsEnabled);
      await _pinVerifierService.restoreSnapshot(pinSnapshot);

      return VaultRestoreResult(
        restoredAccountCount: accounts.length,
        restoredPasswordCount: passwordEntries.length,
        settings: settings,
      );
    } on SecretBoxAuthenticationError {
      throw const VaultBackupException('The backup passphrase is incorrect.');
    } on FormatException {
      throw const VaultBackupException('This backup is not valid JSON.');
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

class VaultRestoreResult {
  const VaultRestoreResult({
    required this.restoredAccountCount,
    required this.restoredPasswordCount,
    required this.settings,
  });

  final int restoredAccountCount;
  final int restoredPasswordCount;
  final SettingsSnapshot settings;
}

class VaultBackupException implements Exception {
  const VaultBackupException(this.message);

  final String message;

  @override
  String toString() => message;
}
