import 'dart:math';

import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:authenticator/core/security/vault-encryption-service.dart';
import 'package:authenticator/data/models/authenticator-account.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AuthenticatorRepository {
  Future<List<AuthenticatorAccountDraft>> getAccounts();

  Future<List<AuthenticatorAccountDraft>> saveAccounts(
    List<AuthenticatorAccountDraft> accounts,
  );
}

class LocalAuthenticatorRepository implements AuthenticatorRepository {
  LocalAuthenticatorRepository({VaultEncryptionService? encryptionService})
    : _encryptionService =
          encryptionService ??
          LocalVaultEncryptionService(const FlutterSecureStorageService());

  static const _accountsStorageKey = 'authenticator_accounts_v1';

  final VaultEncryptionService _encryptionService;

  @override
  Future<List<AuthenticatorAccountDraft>> getAccounts() async {
    final storedAccounts = await _readStoredAccounts();
    final drafts = <AuthenticatorAccountDraft>[];

    for (final account in storedAccounts) {
      final secret = await _encryptionService.decrypt(account.encryptedSecret);
      drafts.add(
        AuthenticatorAccountDraft(
          id: account.id,
          issuer: account.issuer,
          accountName: account.accountName,
          secret: secret,
          algorithm: account.algorithm,
          digits: account.digits,
          period: account.period,
          iconKey: account.iconKey ?? normalizeAuthenticatorIconKey(account.issuer),
          backupCodes: account.backupCodes,
        ),
      );
    }

    return drafts;
  }

  @override
  Future<List<AuthenticatorAccountDraft>> saveAccounts(
    List<AuthenticatorAccountDraft> accounts,
  ) async {
    final existingAccounts = await _readStoredAccounts();
    final existingById = {
      for (final account in existingAccounts) account.id: account,
    };
    final now = DateTime.now().toUtc();
    final storedAccounts = <AuthenticatorAccount>[];
    final normalizedDrafts = <AuthenticatorAccountDraft>[];

    for (var index = 0; index < accounts.length; index++) {
      final draft = accounts[index];
      final id = draft.id ?? _generateId();
      final existingAccount = existingById[id];
      final normalizedSecret = draft.normalizedSecret;
      final encryptedSecret = await _encryptionService.encrypt(normalizedSecret);

      storedAccounts.add(
        AuthenticatorAccount(
          id: id,
          issuer: draft.issuer,
          accountName: draft.accountName,
          encryptedSecret: encryptedSecret,
          algorithm: draft.algorithm,
          digits: draft.digits,
          period: draft.period,
          iconKey: draft.iconKey ?? normalizeAuthenticatorIconKey(draft.issuer),
          backupCodes: draft.backupCodes,
          createdAt: existingAccount?.createdAt ?? now,
          updatedAt: now,
          sortIndex: index,
        ),
      );
      normalizedDrafts.add(draft.copyWith(id: id, secret: normalizedSecret));
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _accountsStorageKey,
      AuthenticatorAccount.encodeList(storedAccounts),
    );

    return normalizedDrafts;
  }

  Future<List<AuthenticatorAccount>> _readStoredAccounts() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_accountsStorageKey);
    if (encoded == null || encoded.isEmpty) {
      return const <AuthenticatorAccount>[];
    }

    final accounts = AuthenticatorAccount.decodeList(encoded);
    accounts.sort((left, right) => left.sortIndex.compareTo(right.sortIndex));
    return accounts;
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
