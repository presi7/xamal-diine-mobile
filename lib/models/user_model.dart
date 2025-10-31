class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String language;
  final bool notificationsEnabled;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.language,
    required this.notificationsEnabled,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      language: json['language'] as String? ?? 'fr',
      notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'language': language,
      'notifications_enabled': notificationsEnabled,
    };
  }
}
