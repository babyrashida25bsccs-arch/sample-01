import '../models/auth_user.dart';

/// Contract for real backend authentication (e.g. Firebase Auth, Supabase, or REST JWT).
abstract class AuthService {
  AuthUser? get currentUser;
  bool get isConfigured;

  Future<AuthUser> signIn({required String email, required String password});

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset({required String email});

  Future<void> signOut();
}

/// Default implementation used until a real authentication backend is configured.
/// Never fakes authentication or invents backend credentials.
class BackendAuthService implements AuthService {
  BackendAuthService();

  AuthUser? _currentUser;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  bool get isConfigured => false;

  @override
  Future<AuthUser> signIn({required String email, required String password}) async {
    throw const AuthException(
      'Authentication backend is not configured yet. Connect Firebase Auth, Supabase, or your REST API to sign in.',
      code: 'backend-not-configured',
    );
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    throw const AuthException(
      'Authentication backend is not configured yet. Connect Firebase Auth, Supabase, or your REST API to create accounts.',
      code: 'backend-not-configured',
    );
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {
    throw const AuthException(
      'Password reset requires a configured backend email service.',
      code: 'backend-not-configured',
    );
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}
