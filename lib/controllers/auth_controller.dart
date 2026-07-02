import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_service.dart';
// import '../models/app_user.dart';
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

  AuthController(this._service) : super(const AsyncValue.data(null));

  Future<String?> loginWithEmail(String email, String pass) async {
    state = const AsyncValue.loading();
    final result = await _service.loginWithEmail(email, pass);
    if (result.success) {
      state = AsyncValue.data(result.user as AppUser?);
      return null;
    }
    state = const AsyncValue.data(null);
    return result.errorMessage;
  }

  Future<String?> loginWithGoogle() async {
    state = const AsyncValue.loading();
    final result = await _service.loginWithGoogle();
    if (result.success) {
      state = AsyncValue.data(result.user as AppUser?);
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