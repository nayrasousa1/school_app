import 'package:desafio_escolar_caxiense/models/app_user.dart';

import '../models/auth_result.dart';
import '../repositories/auth_repository.dart';

class AuthService {
  final AuthRepository _repo;
  AuthService(this._repo);

  Future<AuthResult> loginWithEmail(String email, String pass) async {
    if (email.isEmpty || pass.isEmpty) {
      return const AuthResult.fail('Preencha email e senha.');
    }
    try {
      final user = await _repo.signInWithEmail(email, pass);
      return AuthResult.ok(user as AppUser?);
    } catch (e) {
      return AuthResult.fail(_traduzErro(e.toString()));
    }
  }

  Future<AuthResult> loginWithGoogle() async {
    try {
      final user = await _repo.signInWithGoogle();
      if (user == null) return const AuthResult.fail('Login cancelado.');
      return AuthResult.ok(user as AppUser?);
    } catch (e) {
      return AuthResult.fail(_traduzErro(e.toString()));
    }
  }

  Future<void> logout() => _repo.signOut();

  String _traduzErro(String erro) {
    if (erro.contains('user-not-found')) return 'Usuário não encontrado.';
    if (erro.contains('wrong-password')) return 'Senha incorreta.';
    if (erro.contains('invalid-email')) return 'Email inválido.';
    if (erro.contains('network')) return 'Sem conexão com a internet.';
    return 'Erro ao fazer login. Tente novamente.';
  }
}