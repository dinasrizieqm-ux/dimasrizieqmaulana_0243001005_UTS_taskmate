class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    this.emailVerified,
    required this.name,
    required this.pictureUrl,
    this.createdAt,
  });

  final String id;
  final String? email;
  final bool? emailVerified;
  final String? name;
  final String? pictureUrl;
  final DateTime? createdAt;

  String get displayName => name?.trim().isNotEmpty == true
      ? name!.trim()
      : email?.trim().isNotEmpty == true
      ? email!.trim()
      : 'Dimas';

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String? ?? '',
    email: json['email'] as String?,
    emailVerified: json['email_verified'] as bool?,
    name: json['name'] as String?,
    pictureUrl: json['picture_url'] as String?,
    createdAt: switch (json['created_at']) {
      final String value => DateTime.tryParse(value),
      _ => null,
    },
  );
}
