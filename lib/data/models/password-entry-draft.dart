class PasswordEntryDraft {
  const PasswordEntryDraft({
    required this.serviceName,
    required this.url,
    required this.username,
    required this.password,
    required this.notes,
    this.id,
    this.iconKey,
  });

  final String? id;
  final String serviceName;
  final String url;
  final String username;
  final String password;
  final String notes;
  final String? iconKey;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceName': serviceName,
      'url': url,
      'username': username,
      'password': password,
      'notes': notes,
      'iconKey': iconKey,
    };
  }

  factory PasswordEntryDraft.fromJson(Map<String, dynamic> json) {
    return PasswordEntryDraft(
      id: json['id'] as String?,
      serviceName: json['serviceName'] as String? ?? '',
      url: json['url'] as String? ?? '',
      username: json['username'] as String? ?? '',
      password: json['password'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      iconKey: json['iconKey'] as String?,
    );
  }

  PasswordEntryDraft copyWith({
    String? id,
    String? serviceName,
    String? url,
    String? username,
    String? password,
    String? notes,
    String? iconKey,
  }) {
    return PasswordEntryDraft(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      url: url ?? this.url,
      username: username ?? this.username,
      password: password ?? this.password,
      notes: notes ?? this.notes,
      iconKey: iconKey ?? this.iconKey,
    );
  }
}
