import 'package:flutter/foundation.dart';
import 'package:shineon_car_wash/models/customer_account.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/services/auth_service.dart';

/// Holds onboarding and authenticated customer session state.
class AppSession extends ChangeNotifier {
  AppSession({
    AuthBackend? authBackend,
    bool hasCompletedOnboarding = false,
    CustomerAccount? currentUser,
  })  : _authBackend = authBackend ?? LocalAuthBackend(),
        _hasCompletedOnboarding = hasCompletedOnboarding,
        _currentUser = currentUser;

  final AuthBackend _authBackend;
  bool _hasCompletedOnboarding;
  CustomerAccount? _currentUser;

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  CustomerAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  List<WashBooking> get bookings => _currentUser?.bookings ?? const [];

  void completeOnboarding() {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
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
    _hasCompletedOnboarding = true;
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
    _hasCompletedOnboarding = true;
    _currentUser = account;
    notifyListeners();
    return account;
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
