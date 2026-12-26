import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/case.dart';
import '../models/ong.dart';
import 'app_mode.dart';
import 'auth_service.dart';
import 'cases_repository.dart';

/// Firebase Auth implementation. User profiles live in the Firestore `user`
/// collection, keyed by uid, exactly as in the 2020 app.
class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  AppMode get mode => AppMode.firebase;

  @override
  Future<AppUser?> currentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUser(id: user.uid, mode: AppMode.firebase);
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Email ou senha inválidos',
      );
    }
    return AppUser(id: user.uid, mode: AppMode.firebase);
  }

  /// Whether [error] is Firebase Auth rejecting a sign-up because the email
  /// is already registered. Pure so it can be unit-tested without live
  /// Firebase.
  static bool isEmailAlreadyInUse(Object error) =>
      error is FirebaseAuthException && error.code == 'email-already-in-use';

  @override
  Future<AppUser> signUp(String name, String email, String password) async {
    // No duplicate-email pre-check against Firestore: that query runs
    // unauthenticated and strict security rules (correctly) deny listing
    // the `user` collection, which broke registration entirely. Firebase
    // Auth itself rejects duplicate emails with 'email-already-in-use'.
    final UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      if (isEmailAlreadyInUse(error)) {
        throw const EmailAlreadyRegisteredException();
      }
      rethrow;
    }
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'sign-up-failed',
        message: 'Não foi possível efetuar o cadastro',
      );
    }
    await _firestore.collection('user').doc(user.uid).set(<String, dynamic>{
      'name': name,
      'email': email,
    });
    return AppUser(id: user.uid, mode: AppMode.firebase, name: name);
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

/// Firestore implementation. Collection and field names are preserved from
/// the 2020 data model:
///
/// - `cases`: `title`, `description`, `valor`, `ong` (ONG document id)
/// - `ongs`: `name`, `email`, `whatsapp`, `city`, `state`
/// - `user`: `name`, `email`
/// - `user_case_relation`: `user`, `case`, `liked`, `lastAccessed`
class FirebaseCasesRepository implements CasesRepository {
  FirebaseCasesRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<Ong> _getOng(String ongId) async {
    final snapshot = await _firestore.collection('ongs').doc(ongId).get();
    return Ong.fromMap(snapshot.id, snapshot.data());
  }

  Future<Case> _caseFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) async {
    final data = doc.data();
    final ongId = data?['ong'];
    final ong = ongId is String ? await _getOng(ongId) : Ong.fromMap('', null);
    return Case.fromMap(doc.id, data, ong);
  }

  /// Applies the `user_case_relation` rows for [userId] onto [cases].
  Future<List<Case>> _applyLikes(String userId, List<Case> cases) async {
    for (final casee in cases) {
      final relation = await _relationFor(userId, casee.id);
      if (relation == null) {
        casee.setLiked(false);
        casee.setLastAccessed(null);
      } else {
        casee.setLiked(relation.data()?['liked'] == true);
        casee.setLastAccessed(parseTimestamp(relation.data()?['lastAccessed']));
      }
    }
    return cases;
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _relationFor(
    String userId,
    String caseId,
  ) async {
    final result = await _firestore
        .collection('user_case_relation')
        .where('case', isEqualTo: caseId)
        .where('user', isEqualTo: userId)
        .limit(1)
        .get();
    return result.docs.isEmpty ? null : result.docs.first;
  }

  @override
  Stream<List<Case>> watchCases(String userId) {
    return _firestore.collection('cases').snapshots().asyncMap((
      snapshot,
    ) async {
      final cases = <Case>[];
      for (final doc in snapshot.docs) {
        cases.add(await _caseFromDoc(doc));
      }
      return _applyLikes(userId, cases);
    });
  }

  @override
  Future<List<Case>> getLikedCases(String userId) async {
    final result = await _firestore
        .collection('user_case_relation')
        .where('user', isEqualTo: userId)
        .where('liked', isEqualTo: true)
        .get();

    final cases = <Case>[];
    for (final relation in result.docs) {
      final caseId = relation.data()['case'];
      if (caseId is! String) continue;
      final doc = await _firestore.collection('cases').doc(caseId).get();
      if (!doc.exists) continue;
      final casee = await _caseFromDoc(doc);
      casee.setLiked(true);
      casee.setLastAccessed(parseTimestamp(relation.data()['lastAccessed']));
      cases.add(casee);
    }
    return cases;
  }

  @override
  Future<bool> toggleLike(String userId, Case casee) async {
    final relation = await _relationFor(userId, casee.id);
    if (relation == null) {
      await _firestore.collection('user_case_relation').add(<String, dynamic>{
        'case': casee.id,
        'lastAccessed': null,
        'liked': true,
        'user': userId,
      });
      return true;
    }
    final newLiked = relation.data()?['liked'] != true;
    await relation.reference.update(<String, dynamic>{'liked': newLiked});
    return newLiked;
  }

  @override
  Future<String?> getUserName(String userId) async {
    final doc = await _firestore.collection('user').doc(userId).get();
    final name = doc.data()?['name'];
    return name is String ? name : null;
  }

  /// Firestore stores `lastAccessed` as a [Timestamp]; tolerate nulls and
  /// unexpected types from legacy documents.
  static DateTime? parseTimestamp(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    return null;
  }
}
