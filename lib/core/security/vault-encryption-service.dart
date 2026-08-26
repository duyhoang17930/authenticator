import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:cryptography/cryptography.dart';

abstract interface class VaultEncryptionService {
  Future<String> encrypt(String value);

  Future<String> decrypt(String value);
}

class LocalVaultEncryptionService implements VaultEncryptionService {
  LocalVaultEncryptionService(this._secureStorage);

  static const _vaultKeyStorageKey = 'authenticator_vault_key';

  final SecureStorageService _secureStorage;
  final Cipher _cipher = AesGcm.with256bits();

  @override
  Future<String> encrypt(String value) async {
    final secretKey = SecretKey(await _readOrCreateVaultKey());
    final secretBox = await _cipher.encrypt(
      utf8.encode(value),
      secretKey: secretKey,
      nonce: _randomBytes(12),
    );

    return jsonEncode({
      'n': base64Encode(secretBox.nonce),
      'c': base64Encode(secretBox.cipherText),
      'm': base64Encode(secretBox.mac.bytes),
    });
  }

  @override
  Future<String> decrypt(String value) async {
    final payload = jsonDecode(value) as Map<String, dynamic>;
    final secretKey = SecretKey(await _readOrCreateVaultKey());
    final secretBox = SecretBox(
      base64Decode(payload['c'] as String),
      nonce: base64Decode(payload['n'] as String),
      mac: Mac(base64Decode(payload['m'] as String)),
    );
    final decrypted = await _cipher.decrypt(secretBox, secretKey: secretKey);

    return utf8.decode(decrypted);
  }

  Future<Uint8List> _readOrCreateVaultKey() async {
    final stored = await _secureStorage.read(_vaultKeyStorageKey);
    if (stored != null && stored.isNotEmpty) {
      return Uint8List.fromList(base64Decode(stored));
    }

    final generated = _randomBytes(32);
    await _secureStorage.write(
      key: _vaultKeyStorageKey,
      value: base64Encode(generated),
    );
    return generated;
  }

  Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }
}
