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

  String get normalizedSecret =>
      secret.replaceAll(RegExp(r'\s+'), '').toUpperCase();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'issuer': issuer,
      'accountName': accountName,
      'secret': secret,
      'algorithm': algorithm.label,
      'digits': digits,
      'period': period,
      'iconKey': iconKey,
    };
  }

  factory AuthenticatorAccountDraft.fromJson(Map<String, dynamic> json) {
    return AuthenticatorAccountDraft(
      id: json['id'] as String?,
      issuer: json['issuer'] as String? ?? '',
      accountName: json['accountName'] as String? ?? '',
      secret: json['secret'] as String? ?? '',
      algorithm: TotpAlgorithm.fromString(
        json['algorithm'] as String? ?? TotpAlgorithm.sha1.label,
      ),
      digits: json['digits'] as int? ?? 6,
      period: json['period'] as int? ?? 30,
      iconKey: json['iconKey'] as String?,
    );
  }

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
