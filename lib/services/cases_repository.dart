import '../models/case.dart';

/// Case/like data access, abstracted so screens never call Firestore
/// directly.
///
/// Implemented by `FirebaseCasesRepository` (Firestore collections `cases`,
/// `ongs`, `user`, `user_case_relation`, field names preserved from 2020)
/// and `DemoCasesRepository` (seeded fictional data, likes in
/// shared_preferences).
abstract class CasesRepository {
  /// Live list of all cases, with [userId]'s likes applied.
  Stream<List<Case>> watchCases(String userId);

  /// Cases [userId] has liked.
  Future<List<Case>> getLikedCases(String userId);

  /// Flips the liked state of [casee] for [userId] and returns the new state.
  Future<bool> toggleLike(String userId, Case casee);

  /// Display name for the settings screen, if known.
  Future<String?> getUserName(String userId);
}
