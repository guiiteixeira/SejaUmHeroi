import 'app_mode.dart';
import 'auth_service.dart';
import 'cases_repository.dart';
import 'demo_services.dart';
import 'firebase_services.dart';

/// Holds both backends so a single build can offer Firebase login/register
/// and demo mode side by side.
///
/// [firebaseAuth]/[firebaseCases] are null when Firebase initialization
/// failed (e.g. missing config on a platform); the UI then keeps demo mode
/// available and shows a clear error instead of crashing.
class AppServices {
  AppServices({
    required this.demoAuth,
    required this.demoCases,
    this.firebaseAuth,
    this.firebaseCases,
    this.firebaseError,
    this.forceDemo = demoModeForced,
  });

  factory AppServices.firebaseAvailable() {
    return AppServices(
      demoAuth: DemoAuthService(),
      demoCases: DemoCasesRepository(),
      firebaseAuth: FirebaseAuthService(),
      firebaseCases: FirebaseCasesRepository(),
    );
  }

  factory AppServices.firebaseUnavailable(Object error) {
    return AppServices(
      demoAuth: DemoAuthService(),
      demoCases: DemoCasesRepository(),
      firebaseError: error,
    );
  }

  final DemoAuthService demoAuth;
  final DemoCasesRepository demoCases;
  final AuthService? firebaseAuth;
  final CasesRepository? firebaseCases;
  final Object? firebaseError;

  /// True when built/run with `--dart-define=DEMO_MODE=true`.
  final bool forceDemo;

  bool get firebaseAvailable => firebaseAuth != null && firebaseCases != null;

  AuthService authFor(AppUser user) => user.isDemo ? demoAuth : firebaseAuth!;

  CasesRepository casesFor(AppUser user) =>
      user.isDemo ? demoCases : firebaseCases!;
}
