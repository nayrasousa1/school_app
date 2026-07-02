import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
// import '../models/app_user.dart';
import '../models/models.dart';


class AuthRepository {
  final _auth = FirebaseAuth.instance;

  AppUser _toAppUser(User u, String provider) => AppUser(
    uid: u.uid,
    name: u.displayName ?? u.email?.split('@').first ?? 'Aluno',
    school: '',
    classRoom: '',
    xp: 0,
    level: 1,
    streakDays: 0,
    totalCorrect: 0,
    medalIds: const [],
    lastPlayedAt: null,
  );

  Future<AppUser> signInWithEmail(String email, String pass) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: pass,
    );
    return _toAppUser(cred.user!, 'email');
  }

  Future<AppUser> registerWithEmail(String email, String pass, String name) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: pass,
    );
    await cred.user!.updateDisplayName(name);
    return _toAppUser(cred.user!, 'email');
  }

  Future<AppUser?> signInWithGoogle() async {
    final googleSignIn = GoogleSignIn.instance;

    await googleSignIn.initialize();

    final googleUser = await googleSignIn.authenticate();

    final googleAuth = googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    return _toAppUser(cred.user!, 'google');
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

  Future<AppUser> confirmPhoneCode(String verificationId, String smsCode) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    final cred = await _auth.signInWithCredential(credential);
    return _toAppUser(cred.user!, 'phone');
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await GoogleSignIn.instance.signOut();
  }
}