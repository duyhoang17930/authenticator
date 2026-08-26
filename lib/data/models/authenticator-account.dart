import 'package:authenticator/data/models/totp-algorithm.dart';

class AuthenticatorAccount {
  const AuthenticatorAccount({
    required this.id,
    required this.issuer,
    required this.accountName,
    required this.encryptedSecret,
    required this.algorithm,
    required this.digits,
    required this.period,
    required this.createdAt,
    required this.updatedAt,
    required this.sortIndex,
    this.iconKey,
  });

  final String id;
  final String issuer;
  final String accountName;
  final String encryptedSecret;
  final TotpAlgorithm algorithm;
  final int digits;
  final int period;
  final String? iconKey;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int sortIndex;
}
