import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SecureStorageService {
  Future<String?> read(String key);

  Future<void> write({required String key, required String value});

  Future<void> delete(String key);

  Future<void> deleteAll();
}

// Default storage uses EncryptedSharedPreferences on Android so that the
// PIN hash/salt survives cold-boots on emulators and devices without a
// system lock-screen configured in the Android Keystore.
const _defaultStorage = FlutterSecureStorage(
  aOptions: AndroidOptions(encryptedSharedPreferences: true),
);

class FlutterSecureStorageService implements SecureStorageService {
  const FlutterSecureStorageService([
    this._storage = _defaultStorage,
  ]);

  final FlutterSecureStorage _storage;


  @override
  Future<String?> read(String key) {
    return _storage.read(key: key);
  }

  @override
  Future<void> write({required String key, required String value}) {
    return _storage.write(key: key, value: value);
  }

  @override
  Future<void> delete(String key) {
    return _storage.delete(key: key);
  }

  @override
  Future<void> deleteAll() {
    return _storage.deleteAll();
  }
}
