import 'models.dart';

// CORREÇÃO — antes importava '../models/app_user.dart', que define um
// AppUser diferente (com email/provider/photoUrl) do AppUser em models.dart
// (com school/classRoom/xp/level/medalIds). O resto do app inteiro usa o
// AppUser de models.dart, então o cast "result.user as AppUser?" nos
// controllers falhava silenciosamente em runtime porque eram tipos
// incompatíveis de arquivos diferentes, mesmo tendo o mesmo nome.
// Corrigido: AuthResult agora usa o AppUser de models.dart.
class AuthResult {
  final bool success;
  final AppUser? user;
  final String? errorMessage;

  const AuthResult.ok(this.user) : success = true, errorMessage = null;
  const AuthResult.fail(this.errorMessage) : success = false, user = null;
}
