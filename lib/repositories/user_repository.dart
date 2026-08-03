import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';


class UserRepository {
  final FirebaseFirestore _db;
  UserRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');


  Future<AppUser?> fetch(String uid) async {
    final snap = await _users.doc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    return AppUser.fromMap(snap.data()!, uid);
  }

  Future<AppUser> getOrCreate(AppUser candidate) async {
    final ref = _users.doc(candidate.uid);
    final snap = await ref.get();
    if (snap.exists && snap.data() != null) {
      return AppUser.fromMap(snap.data()!, candidate.uid);
    }
    await ref.set(candidate.toMap());
    return candidate;
  }

 Future<void> save(AppUser user) async {
    await _users.doc(user.uid).set(
          user.toMap(),
          SetOptions(merge: true),
        );
  }
}
