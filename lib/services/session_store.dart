import 'package:shared_preferences/shared_preferences.dart';

/// Persists lightweight session flags (e.g. onboarding completion) locally.
class SessionStore {
  SessionStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _onboardingKey = 'shineon.onboarding.completed';

  bool get hasCompletedOnboarding =>
      _prefs.getBool(_onboardingKey) ?? false;

  Future<void> saveOnboardingCompleted(bool value) =>
      _prefs.setBool(_onboardingKey, value);

  static Future<SessionStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    return SessionStore(prefs);
  }
}
