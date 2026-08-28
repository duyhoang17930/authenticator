import 'package:authenticator/core/security/pin-verifier-service.dart';
import 'package:authenticator/core/security/secure-storage-service.dart';
import 'package:authenticator/data/models/authenticator-account-draft.dart';
import 'package:authenticator/data/models/password-entry-draft.dart';
import 'package:authenticator/features/authenticator/data/authenticator-repository.dart';
import 'package:authenticator/features/onboarding/data/onboarding-local-store.dart';
import 'package:authenticator/features/passwords/data/password-repository.dart';
import 'package:authenticator/features/settings/data/vault-backup-service.dart';
import 'package:authenticator/features/settings/settings-local-store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('exports and restores an encrypted backup', () async {
    final authenticatorRepository = _MemoryAuthenticatorRepository([
      const AuthenticatorAccountDraft(
        id: 'github',
        issuer: 'GitHub',
        accountName: 'alice@example.com',
        secret: 'ABCD EFGH',
      ),
    ]);
    final passwordRepository = _MemoryPasswordRepository([
      const PasswordEntryDraft(
        id: 'mail',
        serviceName: 'Mail',
        url: 'https://mail.example.com',
        username: 'alice',
        password: 'sup3r-secret',
        notes: 'Primary inbox',
      ),
    ]);
    final settingsStore = SettingsLocalStore();
    final onboardingStore = OnboardingLocalStore();
    final pinVerifierService = PinVerifierService(_MemorySecureStorage());
    final backupService = VaultBackupService(
      authenticatorRepository: authenticatorRepository,
      passwordRepository: passwordRepository,
      settingsStore: settingsStore,
      onboardingStore: onboardingStore,
      pinVerifierService: pinVerifierService,
    );

    await settingsStore.setThemeMode(ThemeMode.dark);
    await settingsStore.setAppleWatchEnabled(true);
    await settingsStore.setAutoLockTimeout(const Duration(minutes: 5));
    await settingsStore.setOtpClipboardTimeout(const Duration(minutes: 1));
    await settingsStore.setPasswordClipboardTimeout(Duration.zero);
    await settingsStore.setSelectedAppIconId('mint');
    await onboardingStore.setBiometricsEnabled(true);
    await pinVerifierService.savePin('123456');

    final backup = await backupService.exportBackup(passphrase: 'backup-pass');

    await authenticatorRepository.saveAccounts(const []);
    await passwordRepository.saveEntries(const []);
    await settingsStore.setThemeMode(ThemeMode.light);
    await settingsStore.setAppleWatchEnabled(false);
    await settingsStore.setAutoLockTimeout(const Duration(seconds: 30));
    await settingsStore.setOtpClipboardTimeout(const Duration(seconds: 30));
    await settingsStore.setPasswordClipboardTimeout(const Duration(minutes: 1));
    await settingsStore.setSelectedAppIconId('default');
    await onboardingStore.setBiometricsEnabled(false);
    await pinVerifierService.clearPin();

    final result = await backupService.restoreBackup(
      backupCode: backup,
      passphrase: 'backup-pass',
    );

    expect(result.restoredAccountCount, 1);
    expect(result.restoredPasswordCount, 1);
    expect(result.settings.themeMode, ThemeMode.dark);

    final restoredAccounts = await authenticatorRepository.getAccounts();
    final restoredPasswords = await passwordRepository.getEntries();
    final restoredSettings = await settingsStore.getSnapshot();

    expect(restoredAccounts.single.issuer, 'GitHub');
    expect(restoredAccounts.single.normalizedSecret, 'ABCDEFGH');
    expect(restoredPasswords.single.password, 'sup3r-secret');
    expect(restoredSettings.appleWatchEnabled, isTrue);
    expect(restoredSettings.autoLockTimeout, const Duration(minutes: 5));
    expect(restoredSettings.otpClipboardTimeout, const Duration(minutes: 1));
    expect(restoredSettings.passwordClipboardTimeout, Duration.zero);
    expect(restoredSettings.selectedAppIconId, 'mint');
    expect(await onboardingStore.isBiometricsEnabled(), isTrue);
    expect(await pinVerifierService.verifyPin('123456'), isTrue);
  });

  test('rejects a restore with the wrong passphrase', () async {
    final backupService = VaultBackupService(
      authenticatorRepository: _MemoryAuthenticatorRepository(const []),
      passwordRepository: _MemoryPasswordRepository(const []),
      settingsStore: SettingsLocalStore(),
      onboardingStore: OnboardingLocalStore(),
      pinVerifierService: PinVerifierService(_MemorySecureStorage()),
    );

    final backup = await backupService.exportBackup(passphrase: 'correct-pass');

    expect(
      () => backupService.restoreBackup(
        backupCode: backup,
        passphrase: 'wrong-pass',
      ),
      throwsA(
        isA<VaultBackupException>().having(
          (error) => error.message,
          'message',
          'The backup passphrase is incorrect.',
        ),
      ),
    );
  });
}

class _MemoryAuthenticatorRepository implements AuthenticatorRepository {
  _MemoryAuthenticatorRepository(
    List<AuthenticatorAccountDraft> initialAccounts,
  ) : _accounts = List<AuthenticatorAccountDraft>.from(initialAccounts);

  List<AuthenticatorAccountDraft> _accounts;

  @override
  Future<List<AuthenticatorAccountDraft>> getAccounts() async {
    return List<AuthenticatorAccountDraft>.from(_accounts);
  }

  @override
  Future<List<AuthenticatorAccountDraft>> saveAccounts(
    List<AuthenticatorAccountDraft> accounts,
  ) async {
    _accounts = List<AuthenticatorAccountDraft>.from(accounts);
    return getAccounts();
  }
}

class _MemoryPasswordRepository implements PasswordRepository {
  _MemoryPasswordRepository(List<PasswordEntryDraft> initialEntries)
    : _entries = List<PasswordEntryDraft>.from(initialEntries);

  List<PasswordEntryDraft> _entries;

  @override
  Future<List<PasswordEntryDraft>> getEntries() async {
    return List<PasswordEntryDraft>.from(_entries);
  }

  @override
  Future<List<PasswordEntryDraft>> saveEntries(
    List<PasswordEntryDraft> entries,
  ) async {
    _entries = List<PasswordEntryDraft>.from(entries);
    return getEntries();
  }
}

class _MemorySecureStorage implements SecureStorageService {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }

  @override
  Future<void> deleteAll() async {
    _values.clear();
  }

  @override
  Future<String?> read(String key) async {
    return _values[key];
  }

  @override
  Future<void> write({required String key, required String value}) async {
    _values[key] = value;
  }
}
