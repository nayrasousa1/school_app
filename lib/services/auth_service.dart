import '../models/models.dart';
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
      return AuthResult.ok(user);
    } catch (e) {
      return AuthResult.fail(_traduzErro(e.toString()));
    }
  }

  Future<AuthResult> registerWithEmail(
    String email,
    String pass,
    String name, {
    String school = '',
    String classRoom = '',
  }) async {
    if (email.isEmpty || pass.isEmpty || name.isEmpty) {
      return const AuthResult.fail('Preencha nome, email e senha.');
    }
    if (pass.length < 6) {
      return const AuthResult.fail('A senha deve ter pelo menos 6 caracteres.');
    }
    try {
      final user = await _repo.registerWithEmail(
        email,
        pass,
        name,
        school: school,
        classRoom: classRoom,
      );
      return AuthResult.ok(user);
    } catch (e) {
      return AuthResult.fail(_traduzErro(e.toString()));
    }
  }

  Future<AuthResult> loginWithGoogle() async {
    try {
      final user = await _repo.signInWithGoogle();
      if (user == null) return const AuthResult.fail('Login cancelado.');
      return AuthResult.ok(user);
    } catch (e) {
      return AuthResult.fail(_traduzErro(e.toString()));
    }
  }

  Future<void> logout() => _repo.signOut();

  String _traduzErro(String erro) {
    if (erro.contains('user-not-found'))      return 'Usuário não encontrado.';
    if (erro.contains('wrong-password'))      return 'Senha incorreta.';
    if (erro.contains('invalid-credential'))  return 'Email ou senha incorretos.';
    if (erro.contains('invalid-email'))       return 'Email inválido.';
    if (erro.contains('email-already-in-use')) return 'Este email já está cadastrado.';
    if (erro.contains('weak-password'))       return 'Senha muito fraca. Use pelo menos 6 caracteres.';
    if (erro.contains('network'))             return 'Sem conexão com a internet.';
    if (erro.contains('canceled') || erro.contains('cancelled')) return 'Login cancelado.';
    if (erro.contains('sign_in_failed') || erro.contains('ApiException')) {
      return 'Falha no login com Google. Verifique a conexão e tente novamente.';
    }
    return 'Erro ao fazer login. Tente novamente.';
  }
}
