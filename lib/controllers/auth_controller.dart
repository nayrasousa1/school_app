import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_service.dart';
import '../models/models.dart';

// Providers do Riverpod
final authRepositoryProvider = Provider((_) => AuthRepository());
final firebaseAuthServiceProvider = Provider(
      (ref) => AuthService(ref.read(authRepositoryProvider)),
);

final currentUserProvider =
StateNotifierProvider<AuthController, AsyncValue<AppUser?>>(
      (ref) => AuthController(ref.read(firebaseAuthServiceProvider)),
);

class AuthController extends StateNotifier<AsyncValue<AppUser?>> {
  final AuthService _service;

  AuthController(this._service) : super(const AsyncValue.loading()) {
    _restoreSession();
  }

  // Tenta restaurar sessão já existente no FirebaseAuth sem precisar
  // de login novamente. Busca o documento do Firestore para ter os dados
  // completos (xp, escola, medalhas), não apenas o objeto Firebase User.
  Future<void> _restoreSession() async {
    try {
      final firebaseUser = fb.FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        state = const AsyncValue.data(null);
        return;
      }

      // CORREÇÃO — antes restaurava o AppUser apenas com uid/name e deixava
      // school, classRoom, xp, level, medalIds em branco/zero porque
      // criava o objeto direto do FirebaseAuth sem consultar o Firestore.
      // Agora faz login implícito pelo repositório para carregar todos os
      // dados salvos. signInWithEmail não funciona aqui (não temos a senha),
      // então usamos _userRepo.fetch() diretamente via AuthRepository.
      final repo = AuthRepository();
      final saved = await repo.fetchCurrentUser(firebaseUser.uid);
      state = AsyncValue.data(saved);
    } catch (_) {
      state = const AsyncValue.data(null);
    }
  }

  Future<String?> loginWithEmail(String email, String pass) async {
    state = const AsyncValue.loading();
    final result = await _service.loginWithEmail(email, pass);
    if (result.success) {
      state = AsyncValue.data(result.user);
      return null;
    }
    state = const AsyncValue.data(null);
    return result.errorMessage;
  }

  Future<String?> loginWithGoogle() async {
    state = const AsyncValue.loading();
    final result = await _service.loginWithGoogle();
    if (result.success) {
      state = AsyncValue.data(result.user);
      return null;
    }
    state = const AsyncValue.data(null);
    return result.errorMessage;
  }

  Future<String?> registerWithEmail(
    String email,
    String pass,
    String name, {
    String school = '',
    String classRoom = '',
  }) async {
    state = const AsyncValue.loading();
    final result = await _service.registerWithEmail(
      email,
      pass,
      name,
      school: school,
      classRoom: classRoom,
    );
    if (result.success) {
      state = AsyncValue.data(result.user);
      return null;
    }
    state = const AsyncValue.data(null);
    return result.errorMessage;
  }

  Future<void> logout() async {
    await _service.logout();
    state = const AsyncValue.data(null);
  }

  void setUser(AppUser user) => state = AsyncValue.data(user);
  void updateUser(AppUser user) => state = AsyncValue.data(user);
  void clearUser() => state = const AsyncValue.data(null);
}
