import 'dart:convert';

import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:authenticator/features/authenticator/data/authenticator-repository.dart';
import 'package:authenticator/features/onboarding/data/onboarding-local-store.dart';
import 'package:authenticator/features/passwords/data/password-repository.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';

class VaultSnapshotService {
  VaultSnapshotService({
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

  static const snapshotVersion = 1;

  final AuthenticatorRepository _authenticatorRepository;
  final PasswordRepository _passwordRepository;
  final SettingsLocalStore _settingsStore;
  final OnboardingLocalStore _onboardingStore;
  final PinVerifierService _pinVerifierService;

  Future<String> exportSnapshotJson() async {
    final accounts = await _authenticatorRepository.getAccounts();
    final passwordEntries = await _passwordRepository.getEntries();
    final settings = await _settingsStore.getSnapshot();
    final biometricsEnabled = await _onboardingStore.isBiometricsEnabled();
    final pinSnapshot = await _pinVerifierService.getSnapshot();

    return jsonEncode({
      'version': snapshotVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'accounts': accounts.map((account) => account.toJson()).toList(),
      'passwordEntries': passwordEntries
          .map((entry) => entry.toJson())
          .toList(),
      'settings': settings.toJson(),
      'biometricsEnabled': biometricsEnabled,
      'pin': pinSnapshot?.toJson(),
    });
  }

  Future<VaultRestoreResult> restoreSnapshotJson(String snapshotJson) async {
    final trimmedSnapshotJson = snapshotJson.trim();
    if (trimmedSnapshotJson.isEmpty) {
      throw const VaultSnapshotException('The synced vault is empty.');
    }

    try {
      final payload = Map<String, dynamic>.from(
        jsonDecode(trimmedSnapshotJson) as Map,
      );
      if ((payload['version'] as int? ?? 0) != snapshotVersion) {
        throw const VaultSnapshotException(
          'This synced vault version is not supported.',
        );
      }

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
    } on FormatException {
      throw const VaultSnapshotException('The synced vault is not valid JSON.');
    } on VaultSnapshotException {
      rethrow;
    } catch (_) {
      throw const VaultSnapshotException(
        'The synced vault could not be restored on this device.',
      );
    }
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

class VaultSnapshotException implements Exception {
  const VaultSnapshotException(this.message);

  final String message;

  @override
  String toString() => message;
}
