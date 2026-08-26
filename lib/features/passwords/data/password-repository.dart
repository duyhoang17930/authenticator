import 'dart:math';

import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:authenticator/core/security/vault-encryption-service.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/data/models/password-entry.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class PasswordRepository {
  Future<List<PasswordEntryDraft>> getEntries();

  Future<List<PasswordEntryDraft>> saveEntries(List<PasswordEntryDraft> entries);
}

class LocalPasswordRepository implements PasswordRepository {
  LocalPasswordRepository({VaultEncryptionService? encryptionService})
    : _encryptionService =
          encryptionService ??
          LocalVaultEncryptionService(const FlutterSecureStorageService());

  static const _entriesStorageKey = 'password_entries_v1';

  final VaultEncryptionService _encryptionService;

  @override
  Future<List<PasswordEntryDraft>> getEntries() async {
    final storedEntries = await _readStoredEntries();
    final drafts = <PasswordEntryDraft>[];

    for (final entry in storedEntries) {
      drafts.add(
        PasswordEntryDraft(
          id: entry.id,
          serviceName: entry.serviceName,
          url: await _encryptionService.decrypt(entry.encryptedUrl),
          username: await _encryptionService.decrypt(entry.encryptedUsername),
          password: await _encryptionService.decrypt(entry.encryptedPassword),
          notes: await _encryptionService.decrypt(entry.encryptedNotes),
          iconKey: entry.iconKey ?? normalizeAuthenticatorIconKey(entry.serviceName),
        ),
      );
    }

    return drafts;
  }

  @override
  Future<List<PasswordEntryDraft>> saveEntries(List<PasswordEntryDraft> entries) async {
    final existingEntries = await _readStoredEntries();
    final existingById = {for (final entry in existingEntries) entry.id: entry};
    final now = DateTime.now().toUtc();
    final storedEntries = <PasswordEntry>[];
    final normalizedDrafts = <PasswordEntryDraft>[];

    for (var index = 0; index < entries.length; index++) {
      final draft = entries[index];
      final id = draft.id ?? _generateId();
      final existingEntry = existingById[id];
      final iconKey = draft.iconKey ?? normalizeAuthenticatorIconKey(draft.serviceName);

      storedEntries.add(
        PasswordEntry(
          id: id,
          serviceName: draft.serviceName,
          encryptedUrl: await _encryptionService.encrypt(draft.url),
          encryptedUsername: await _encryptionService.encrypt(draft.username),
          encryptedPassword: await _encryptionService.encrypt(draft.password),
          encryptedNotes: await _encryptionService.encrypt(draft.notes),
          iconKey: iconKey,
          createdAt: existingEntry?.createdAt ?? now,
          updatedAt: now,
          sortIndex: index,
        ),
      );
      normalizedDrafts.add(draft.copyWith(id: id, iconKey: iconKey));
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _entriesStorageKey,
      PasswordEntry.encodeList(storedEntries),
    );

    return normalizedDrafts;
  }

  Future<List<PasswordEntry>> _readStoredEntries() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_entriesStorageKey);
    if (encoded == null || encoded.isEmpty) {
      return const <PasswordEntry>[];
    }

    final entries = PasswordEntry.decodeList(encoded);
    entries.sort((left, right) => left.sortIndex.compareTo(right.sortIndex));
    return entries;
  }

  String _generateId() {
    final random = Random.secure();
    final buffer = StringBuffer(DateTime.now().microsecondsSinceEpoch);

    for (var index = 0; index < 6; index++) {
      buffer.write(random.nextInt(16).toRadixString(16));
    }

    return buffer.toString();
  }
}
