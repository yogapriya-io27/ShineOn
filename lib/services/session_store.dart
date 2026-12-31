import 'package:shared_preferences/shared_preferences.dart';

/// Persists lightweight session flags and local auth/session state.
class SessionStore {
  SessionStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _onboardingKey = 'shineon.onboarding.completed';
  static const String _rememberMeKey = 'shineon.auth.rememberMe';
  static const String _rememberedEmailKey = 'shineon.auth.rememberedEmail';
  static const String _currentUserIdKey = 'shineon.auth.currentUserId';
  static const String _authStateKey = 'shineon.auth.state';

  bool get hasCompletedOnboarding => _prefs.getBool(_onboardingKey) ?? false;

  Future<void> saveOnboardingCompleted(bool value) =>
      _prefs.setBool(_onboardingKey, value);

  bool get rememberMe => _prefs.getBool(_rememberMeKey) ?? false;

  String? get rememberedEmail => _prefs.getString(_rememberedEmailKey);

  String? get currentUserId => _prefs.getString(_currentUserIdKey);

  Future<void> saveRememberedEmail(String email) =>
      _prefs.setString(_rememberedEmailKey, email);

  Future<void> clearRememberedEmail() => _prefs.remove(_rememberedEmailKey);

  Future<void> saveRememberMe(bool value) => _prefs.setBool(_rememberMeKey, value);

  Future<void> saveCurrentUserId(String userId) =>
      _prefs.setString(_currentUserIdKey, userId);

  Future<void> clearCurrentUserId() => _prefs.remove(_currentUserIdKey);

  /// Clears active session data while keeping onboarding and "remember me" prefs.
  Future<void> clearSession() async {
    await _prefs.remove(_currentUserIdKey);
  }

  String? get authStateJson => _prefs.getString(_authStateKey);

  Future<void> saveAuthState(String json) =>
      _prefs.setString(_authStateKey, json);

  static Future<SessionStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    return SessionStore(prefs);
  }
}
