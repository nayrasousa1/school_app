import 'app_user.dart';

class AuthResult {
  final bool success;
  final AppUser? user;
  final String? errorMessage;

  const AuthResult.ok(this.user) : success = true, errorMessage = null;
  const AuthResult.fail(this.errorMessage) : success = false, user = null;
}