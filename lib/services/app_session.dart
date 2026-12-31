import 'package:flutter/foundation.dart';
import 'package:shineon_car_wash/models/customer_account.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/services/auth_service.dart';
import 'package:shineon_car_wash/services/session_store.dart';

/// Holds onboarding and authenticated customer session state.
class AppSession extends ChangeNotifier {
  AppSession({
    AuthBackend? authBackend,
    bool hasCompletedOnboarding = false,
    CustomerAccount? currentUser,
    SessionStore? store,
  })  : _authBackend = authBackend ?? LocalAuthBackend(),
        // Named params differ from private field names, so initializing formals
        // are not applicable here.
        // ignore: prefer_initializing_formals
        _hasCompletedOnboarding = hasCompletedOnboarding,
        // ignore: prefer_initializing_formals
        _currentUser = currentUser,
        // ignore: prefer_initializing_formals
        _store = store;

  final AuthBackend _authBackend;
  final SessionStore? _store;
  bool _hasCompletedOnboarding;
  CustomerAccount? _currentUser;

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  CustomerAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  List<WashBooking> get bookings => _currentUser?.bookings ?? const [];

  void completeOnboarding() {
    if (_hasCompletedOnboarding) return;
    _markOnboardingCompleted();
    notifyListeners();
  }

  /// Registers a unique customer account with empty personal data.
  Future<CustomerAccount> registerCustomer({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final account = await _authBackend.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
    _markOnboardingCompleted();
    _currentUser = account;
    notifyListeners();
    return account;
  }

  Future<CustomerAccount> signInCustomer({
    required String email,
    required String password,
  }) async {
    final account = await _authBackend.signIn(
      email: email,
      password: password,
    );
    _markOnboardingCompleted();
    _currentUser = account;
    notifyListeners();
    return account;
  }

  void _markOnboardingCompleted() {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    _store?.saveOnboardingCompleted(true);
  }

  Future<void> addBooking(WashBooking booking) async {
    final user = _currentUser;
    if (user == null) return;
    _currentUser = await _authBackend.addBooking(
      userId: user.id,
      booking: booking,
    );
    notifyListeners();
  }

  void signOut() {
    if (_currentUser == null) return;
    _currentUser = null;
    notifyListeners();
  }
}
