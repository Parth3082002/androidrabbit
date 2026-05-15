/// Holds auth only in memory. Never persisted — cold start requires login again.
class AuthSession {
  AuthSession._();

  static String? jwt;
  static String? userId;
  static String? role;

  static bool get isSignedIn => jwt != null && jwt!.isNotEmpty;

  static void setSession({
    required String token,
    required String resolvedUserId,
    required String? resolvedRole,
  }) {
    jwt = token;
    userId = resolvedUserId;
    role = resolvedRole;
  }

  static void clear() {
    jwt = null;
    userId = null;
    role = null;
  }
}
