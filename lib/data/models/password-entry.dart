import 'dart:convert';

class PasswordEntry {
  const PasswordEntry({
    required this.id,
    required this.serviceName,
    required this.encryptedUrl,
    required this.encryptedUsername,
    required this.encryptedPassword,
    required this.encryptedNotes,
    required this.createdAt,
    required this.updatedAt,
    required this.sortIndex,
    this.iconKey,
  });

  final String id;
  final String serviceName;
  final String encryptedUrl;
  final String encryptedUsername;
  final String encryptedPassword;
  final String encryptedNotes;
  final String? iconKey;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int sortIndex;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceName': serviceName,
      'encryptedUrl': encryptedUrl,
      'encryptedUsername': encryptedUsername,
      'encryptedPassword': encryptedPassword,
      'encryptedNotes': encryptedNotes,
      'iconKey': iconKey,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'sortIndex': sortIndex,
    };
  }

  factory PasswordEntry.fromJson(Map<String, dynamic> json) {
    return PasswordEntry(
      id: json['id'] as String,
      serviceName: json['serviceName'] as String,
      encryptedUrl: json['encryptedUrl'] as String,
      encryptedUsername: json['encryptedUsername'] as String,
      encryptedPassword: json['encryptedPassword'] as String,
      encryptedNotes: json['encryptedNotes'] as String,
      iconKey: json['iconKey'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
      sortIndex: json['sortIndex'] as int,
    );
  }

  static List<PasswordEntry> decodeList(String value) {
    final decoded = jsonDecode(value) as List<dynamic>;

    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .map(PasswordEntry.fromJson)
        .toList();
  }

  static String encodeList(List<PasswordEntry> entries) {
    return jsonEncode(entries.map((entry) => entry.toJson()).toList());
  }
}
