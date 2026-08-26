import 'package:authenticator/data/models/totp-algorithm.dart';

class AuthenticatorAccountDraft {
  const AuthenticatorAccountDraft({
    required this.issuer,
    required this.accountName,
    required this.secret,
    this.algorithm = TotpAlgorithm.sha1,
    this.digits = 6,
    this.period = 30,
    this.iconKey,
  });

  final String issuer;
  final String accountName;
  final String secret;
  final TotpAlgorithm algorithm;
  final int digits;
  final int period;
  final String? iconKey;

  String get normalizedSecret => secret.replaceAll(RegExp(r'\s+'), '').toUpperCase();

  AuthenticatorAccountDraft copyWith({
    String? issuer,
    String? accountName,
    String? secret,
    TotpAlgorithm? algorithm,
    int? digits,
    int? period,
    String? iconKey,
  }) {
    return AuthenticatorAccountDraft(
      issuer: issuer ?? this.issuer,
      accountName: accountName ?? this.accountName,
      secret: secret ?? this.secret,
      algorithm: algorithm ?? this.algorithm,
      digits: digits ?? this.digits,
      period: period ?? this.period,
      iconKey: iconKey ?? this.iconKey,
    );
  }
}
