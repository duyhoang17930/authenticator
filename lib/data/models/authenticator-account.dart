import 'dart:convert';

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
    this.backupCodes = '',
  });

  final String id;
  final String issuer;
  final String accountName;
  final String encryptedSecret;
  final TotpAlgorithm algorithm;
  final int digits;
  final int period;
  final String? iconKey;
  final String backupCodes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int sortIndex;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'issuer': issuer,
      'accountName': accountName,
      'encryptedSecret': encryptedSecret,
      'algorithm': algorithm.label,
      'digits': digits,
      'period': period,
      'iconKey': iconKey,
      'backupCodes': backupCodes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'sortIndex': sortIndex,
    };
  }

  factory AuthenticatorAccount.fromJson(Map<String, dynamic> json) {
    return AuthenticatorAccount(
      id: json['id'] as String,
      issuer: json['issuer'] as String,
      accountName: json['accountName'] as String,
      encryptedSecret: json['encryptedSecret'] as String,
      algorithm: TotpAlgorithm.fromString(json['algorithm'] as String),
      digits: json['digits'] as int,
      period: json['period'] as int,
      iconKey: json['iconKey'] as String?,
      backupCodes: (json['backupCodes'] as String?) ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
      sortIndex: json['sortIndex'] as int,
    );
  }

  static List<AuthenticatorAccount> decodeList(String value) {
    final decoded = jsonDecode(value) as List<dynamic>;

    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .map(AuthenticatorAccount.fromJson)
        .toList();
  }

  static String encodeList(List<AuthenticatorAccount> accounts) {
    return jsonEncode(accounts.map((account) => account.toJson()).toList());
  }
}
