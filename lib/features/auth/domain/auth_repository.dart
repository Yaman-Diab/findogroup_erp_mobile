import 'auth_user.dart';

/// Sign-in contract. The real implementation will call `POST /auth/token`,
/// store the bearer token in secure storage and `GET /me` on later launches
/// (AUTHENTICATION_AND_SECURITY.md §3). Failures are thrown as `Failure`s —
/// bad credentials arrive as a `ValidationFailure` on the `email` field.
abstract class AuthRepository {
  /// The stored session's user, or null when signed out / expired.
  Future<AuthUser?> restore();

  Future<AuthUser> signIn({
    required String email,
    required String password,
    required String deviceName,
  });

  /// Always succeeds locally, even if the server call fails.
  Future<void> signOut();

  /// `POST /auth/forgot-password` — always answers with the same message
  /// (no account enumeration). Returns that message.
  Future<String> forgotPassword(String email);
}
