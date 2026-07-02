class AppUser {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final String? phone;
  final String provider;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.provider,
    this.photoUrl,
    this.phone,
  });
}