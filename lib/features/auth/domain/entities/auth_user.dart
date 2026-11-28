class AuthUser {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;

  const AuthUser({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
  });
}
