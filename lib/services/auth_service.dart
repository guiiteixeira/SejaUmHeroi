import 'app_mode.dart';

/// Authentication, abstracted so screens never call Firebase directly.
///
/// Implemented by `FirebaseAuthService` (real accounts) and
/// `DemoAuthService` (no account, local demo session).
abstract class AuthService {
  AppMode get mode;

  /// The currently signed-in user, if any.
  Future<AppUser?> currentUser();

  /// Signs in with email/password. Throws on invalid credentials.
  Future<AppUser> signIn(String email, String password);

  /// Creates an account and its user profile. Throws
  /// [EmailAlreadyRegisteredException] if the email is taken.
  Future<AppUser> signUp(String name, String email, String password);

  Future<void> signOut();
}

class EmailAlreadyRegisteredException implements Exception {
  const EmailAlreadyRegisteredException();

  @override
  String toString() => 'Email já cadastrado';
}
