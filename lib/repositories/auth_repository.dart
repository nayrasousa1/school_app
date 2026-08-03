import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/models.dart';
import 'user_repository.dart';

class AuthRepository {
  final _auth = FirebaseAuth.instance;
  final UserRepository _userRepo;

  AuthRepository({UserRepository? userRepository})
      : _userRepo = userRepository ?? UserRepository();

  AppUser _toAppUser(
    User u,
    String provider, {
    String school = '',
    String classRoom = '',
    String? nameOverride,
  }) =>
      AppUser(
        uid: u.uid,
        name: nameOverride ??
            u.displayName ??
            u.email?.split('@').first ??
            'Aluno',
        school: school,
        classRoom: classRoom,
        xp: 0,
        level: 1,
        streakDays: 0,
        totalCorrect: 0,
        medalIds: const [],
        lastPlayedAt: null,
      );

  Future<AppUser> _persistAndLoad(
    User u,
    String provider, {
    String school = '',
    String classRoom = '',
    String? nameOverride,
  }) async {
    final candidate = _toAppUser(
      u,
      provider,
      school: school,
      classRoom: classRoom,
      nameOverride: nameOverride,
    );
    return _userRepo.getOrCreate(candidate);
  }

  Future<AppUser> signInWithEmail(String email, String pass) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: pass,
    );
    return _persistAndLoad(cred.user!, 'email');
  }

  Future<AppUser> registerWithEmail(
    String email,
    String pass,
    String name, {
    String school = '',
    String classRoom = '',
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: pass,
    );
    await cred.user!.updateDisplayName(name);
    return _persistAndLoad(
      cred.user!,
      'email',
      school: school,
      classRoom: classRoom,
      nameOverride: name,
    );
  }

  // CORREÇÃO — google_sign_in v7 quebrou a API em várias versões:
  //   v7: construtor GoogleSignIn() removido → usar GoogleSignIn.instance
  //   v7: signIn() removido → usar authenticate()
  //   v7: googleUser.authentication virou síncrono (sem await)
  //   v7: initialize() deve ser chamado UMA VEZ no startup (veja main.dart)
  //
  // O fluxo correto na v7 é:
  //   1. await GoogleSignIn.instance.signOut()  ← limpa sessão anterior
  //   2. await GoogleSignIn.instance.authenticate()  ← abre o seletor de conta
  //   3. googleUser.authentication  ← síncrono na v7, sem await
  Future<AppUser?> signInWithGoogle() async {
    // Limpa sessão anterior para garantir que o seletor de contas apareça
    await GoogleSignIn.instance.signOut();

    // authenticate() é o substituto de signIn() na v7
    final googleUser = await GoogleSignIn.instance.authenticate();

    // Na v7, .authentication é síncrono e só expõe idToken.
    // O accessToken foi separado para um fluxo de autorização distinto;
    // o Firebase aceita o credential apenas com idToken.
    final googleAuth = googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    return _persistAndLoad(cred.user!, 'google');
  }

  Future<void> sendPhoneCode({
    required String phone,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: (cred) async {
        await _auth.signInWithCredential(cred);
      },
      verificationFailed: (e) => onError(e.message ?? 'Erro no envio'),
      codeSent: (id, _) => onCodeSent(id),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<AppUser> confirmPhoneCode(
      String verificationId, String smsCode) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    final cred = await _auth.signInWithCredential(credential);
    return _persistAndLoad(cred.user!, 'phone');
  }

  // Busca o documento salvo no Firestore para o uid atual.
  // Usado na restauração de sessão (quando o Firebase já tem sessão ativa
  // mas o app foi reiniciado e precisa recarregar os dados do aluno).
  Future<AppUser?> fetchCurrentUser(String uid) async {
    return _userRepo.fetch(uid);
  }

  Future<void> signOut() async {
    await _auth.signOut();
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
