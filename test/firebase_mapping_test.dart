import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seja_um_heroi/services/firebase_services.dart';

/// The Firebase implementations talk to live Firebase, so they cannot run in
/// unit tests; what is covered here is the pure mapping/parsing logic they
/// rely on (document shapes are covered in models_test.dart).
void main() {
  group('FirebaseCasesRepository.parseTimestamp', () {
    test('converts a Firestore Timestamp', () {
      final date = DateTime(2020, 8, 15, 12, 30);
      expect(
        FirebaseCasesRepository.parseTimestamp(Timestamp.fromDate(date)),
        date,
      );
    });

    test('passes DateTime through and tolerates null/garbage', () {
      final date = DateTime(2020, 8, 15);
      expect(FirebaseCasesRepository.parseTimestamp(date), date);
      expect(FirebaseCasesRepository.parseTimestamp(null), isNull);
      expect(FirebaseCasesRepository.parseTimestamp('2020-08-15'), isNull);
      expect(FirebaseCasesRepository.parseTimestamp(42), isNull);
    });
  });
}
