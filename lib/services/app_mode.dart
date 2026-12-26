/// Which backend the current session is talking to.
///
/// The app ships with two implementations of the same service interfaces:
/// [AppMode.firebase] (Firebase Auth + Cloud Firestore, the original 2020
/// backend) and [AppMode.demo] (seeded fictional data, likes persisted
/// locally, nothing written to Firestore).
enum AppMode { firebase, demo }

/// A signed-in (or demo) user, independent of the backend that produced it.
class AppUser {
  const AppUser({required this.id, required this.mode, this.name});

  final String id;
  final AppMode mode;
  final String? name;

  bool get isDemo => mode == AppMode.demo;
}

/// Forces demo mode at build/run time, e.g. for screenshots and portfolio
/// demos: `flutter run --dart-define=DEMO_MODE=true`.
const bool demoModeForced = bool.fromEnvironment('DEMO_MODE');

/// Decides where the splash screen should route on launch.
///
/// Pure function so the mode-selection rules are unit-testable without
/// Firebase or widgets.
enum LaunchDestination { demoHome, firebaseHome, login }

LaunchDestination resolveLaunch({
  required bool forceDemo,
  required bool firebaseAvailable,
  required bool hasFirebaseUser,
}) {
  if (forceDemo) return LaunchDestination.demoHome;
  if (firebaseAvailable && hasFirebaseUser) {
    return LaunchDestination.firebaseHome;
  }
  return LaunchDestination.login;
}
