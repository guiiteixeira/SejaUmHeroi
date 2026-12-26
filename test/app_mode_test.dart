import 'package:flutter_test/flutter_test.dart';
import 'package:seja_um_heroi/services/app_mode.dart';
import 'package:seja_um_heroi/services/app_services.dart';
import 'package:seja_um_heroi/services/demo_services.dart';

void main() {
  group('resolveLaunch', () {
    test('forced demo wins over a signed-in Firebase user', () {
      expect(
        resolveLaunch(
          forceDemo: true,
          firebaseAvailable: true,
          hasFirebaseUser: true,
        ),
        LaunchDestination.demoHome,
      );
    });

    test('forced demo works when Firebase is unavailable', () {
      expect(
        resolveLaunch(
          forceDemo: true,
          firebaseAvailable: false,
          hasFirebaseUser: false,
        ),
        LaunchDestination.demoHome,
      );
    });

    test('signed-in Firebase user goes straight home', () {
      expect(
        resolveLaunch(
          forceDemo: false,
          firebaseAvailable: true,
          hasFirebaseUser: true,
        ),
        LaunchDestination.firebaseHome,
      );
    });

    test('signed-out user goes to login', () {
      expect(
        resolveLaunch(
          forceDemo: false,
          firebaseAvailable: true,
          hasFirebaseUser: false,
        ),
        LaunchDestination.login,
      );
    });

    test('Firebase unavailable goes to login (demo still offered there)', () {
      expect(
        resolveLaunch(
          forceDemo: false,
          firebaseAvailable: false,
          hasFirebaseUser: false,
        ),
        LaunchDestination.login,
      );
    });
  });

  group('AppServices', () {
    test('firebaseUnavailable keeps demo services and records the error', () {
      final services = AppServices.firebaseUnavailable(StateError('no plist'));

      expect(services.firebaseAvailable, isFalse);
      expect(services.firebaseAuth, isNull);
      expect(services.firebaseError, isA<StateError>());

      final demoUser = services.demoAuth.enterDemo();
      expect(demoUser.isDemo, isTrue);
      expect(services.authFor(demoUser), same(services.demoAuth));
      expect(services.casesFor(demoUser), same(services.demoCases));
    });

    test('demo auth session starts on enterDemo and ends on signOut', () async {
      final auth = DemoAuthService();
      expect(await auth.currentUser(), isNull);

      final user = auth.enterDemo();
      expect(user.mode, AppMode.demo);
      expect((await auth.currentUser())?.id, DemoAuthService.demoUserId);

      await auth.signOut();
      expect(await auth.currentUser(), isNull);
    });
  });
}
