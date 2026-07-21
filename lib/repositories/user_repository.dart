import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';

// ─────────────────────────────────────────────
//  UserRepository — Cloud Firestore
//  Responsável por criar/ler/atualizar o documento do aluno na coleção
//  "users" (um documento por uid, o mesmo uid do Firebase Authentication).
//  Antes desta classe, nenhum lugar do app escrevia no Firestore: o usuário
//  era criado no Authentication, mas o AppUser (nome, escola, xp, medalhas)
//  vivia só na memória do app enquanto o app estava aberto.
// ─────────────────────────────────────────────
class UserRepository {
  final FirebaseFirestore _db;
  UserRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// Busca o documento do usuário. Retorna null se ainda não existir.
  Future<AppUser?> fetch(String uid) async {
    final snap = await _users.doc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return AppUser.fromMap(snap.data()!, uid);
  }

  /// Cria o documento se ele ainda não existir (primeiro login/cadastro).
  /// Se já existir (login de retorno), retorna os dados já salvos — assim
  /// XP, nível e medalhas não são zerados a cada novo login.
  Future<AppUser> getOrCreate(AppUser candidate) async {
    final ref = _users.doc(candidate.uid);
    final snap = await ref.get();
    if (snap.exists && snap.data() != null) {
      return AppUser.fromMap(snap.data()!, candidate.uid);
    }
    await ref.set(candidate.toMap());
    return candidate;
  }

  /// Sobrescreve/atualiza o documento (ex.: depois de salvar o resultado
  /// de um quiz, para persistir XP/medalhas/streak no servidor).
  Future<void> save(AppUser user) => _users.doc(user.uid).set(user.toMap());
}
