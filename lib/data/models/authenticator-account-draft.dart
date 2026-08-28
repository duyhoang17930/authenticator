import 'package:authenticator/data/models/totp-algorithm.dart';

String normalizeAuthenticatorIconKey(String issuer) {
  final normalized = issuer
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
      .trim();
  if (normalized.isEmpty) return '';

  const aliases = {
    'google': 'google',
    'google llc': 'google',
    'microsoft': 'microsoft',
    'microsoft corporation': 'microsoft',
    'github': 'github',
    'github inc': 'github',
  };

  return aliases[normalized] ?? normalized.replaceAll(' ', '-');
}

class AuthenticatorAccountDraft {
  const AuthenticatorAccountDraft({
    required this.issuer,
    required this.accountName,
    required this.secret,
    this.id,
    this.algorithm = TotpAlgorithm.sha1,
    this.digits = 6,
    this.period = 30,
    this.iconKey,
    this.backupCodes = '',
  });

  final String? id;
  final String issuer;
  final String accountName;
  final String secret;
  final TotpAlgorithm algorithm;
  final int digits;
  final int period;
  final String? iconKey;
  final String backupCodes;

  String get normalizedSecret => secret.replaceAll(RegExp(r'\s+'), '').toUpperCase();

  AuthenticatorAccountDraft copyWith({
    String? id,
    String? issuer,
    String? accountName,
    String? secret,
    TotpAlgorithm? algorithm,
    int? digits,
    int? period,
    String? iconKey,
    String? backupCodes,
  }) {
    return AuthenticatorAccountDraft(
      id: id ?? this.id,
      issuer: issuer ?? this.issuer,
      accountName: accountName ?? this.accountName,
      secret: secret ?? this.secret,
      algorithm: algorithm ?? this.algorithm,
      digits: digits ?? this.digits,
      period: period ?? this.period,
      iconKey: iconKey ?? this.iconKey,
      backupCodes: backupCodes ?? this.backupCodes,
    );
  }
}
