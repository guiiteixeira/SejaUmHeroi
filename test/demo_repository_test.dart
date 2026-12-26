import 'package:flutter_test/flutter_test.dart';
import 'package:seja_um_heroi/services/demo_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('DemoCasesRepository', () {
    test(
      'seeds fictional ONGs and cases with fictional contact data',
      () async {
        final repository = DemoCasesRepository();
        final cases = await repository.watchCases('demo-user').first;

        expect(cases, hasLength(4));
        expect(cases.every((c) => c.title.isNotEmpty), isTrue);
        expect(cases.every((c) => c.value > 0), isTrue);
        // Contact data must be clearly fictional.
        expect(
          cases.every((c) => c.ong.email.endsWith('.example.org')),
          isTrue,
        );
        expect(cases.every((c) => c.ong.whatsapp == '5500000000000'), isTrue);
        expect(cases.every((c) => !c.isLiked()), isTrue);
      },
    );

    test('like/unlike persists locally across repository instances', () async {
      final repository = DemoCasesRepository();
      final cases = await repository.watchCases('demo-user').first;
      final target = cases.first;

      expect(await repository.toggleLike('demo-user', target), isTrue);

      // A fresh repository (as after an app restart) sees the persisted like.
      final restarted = DemoCasesRepository();
      final liked = await restarted.getLikedCases('demo-user');
      expect(liked.map((c) => c.id), contains(target.id));
      expect(liked.single.isLiked(), isTrue);

      final reloaded = await restarted.watchCases('demo-user').first;
      expect(reloaded.firstWhere((c) => c.id == target.id).isLiked(), isTrue);

      expect(await restarted.toggleLike('demo-user', target), isFalse);
      expect(await restarted.getLikedCases('demo-user'), isEmpty);
    });

    test('likes are stored only in shared_preferences', () async {
      final repository = DemoCasesRepository();
      final cases = await repository.watchCases('demo-user').first;
      await repository.toggleLike('demo-user', cases[1]);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList(DemoCasesRepository.likedKey), <String>[
        cases[1].id,
      ]);
    });

    test('user name is the demo visitor label', () async {
      final repository = DemoCasesRepository();
      expect(
        await repository.getUserName('demo-user'),
        DemoAuthService.demoUserName,
      );
    });
  });
}
