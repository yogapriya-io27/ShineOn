import 'package:flutter/foundation.dart';

/// Holds lightweight onboarding and authentication status for startup routing.
class AppSession extends ChangeNotifier {
  AppSession({
    bool hasCompletedOnboarding = false,
    bool isAuthenticated = false,
  })  : _hasCompletedOnboarding = hasCompletedOnboarding,
        _isAuthenticated = isAuthenticated;

  bool _hasCompletedOnboarding;
  bool _isAuthenticated;

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isAuthenticated => _isAuthenticated;

  void completeOnboarding() {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  void signIn() {
    if (_isAuthenticated) return;
    _isAuthenticated = true;
    notifyListeners();
  }

  void signOut() {
    if (!_isAuthenticated) return;
    _isAuthenticated = false;
    notifyListeners();
  }
}
