import 'package:flutter/foundation.dart';
import 'package:shineon_car_wash/models/app_notification.dart';
import 'package:shineon_car_wash/models/booking_slot_availability.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/models/customer_account.dart';
import 'package:shineon_car_wash/models/payment.dart';
import 'package:shineon_car_wash/models/pricing_breakdown.dart';
import 'package:shineon_car_wash/models/service_address.dart';
import 'package:shineon_car_wash/models/support_request.dart';
import 'package:shineon_car_wash/models/vehicle.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/services/auth_service.dart';
import 'package:shineon_car_wash/services/service_catalog.dart';
import 'package:shineon_car_wash/services/session_store.dart';

/// Holds onboarding and authenticated customer session state.
class AppSession extends ChangeNotifier {
  AppSession({
    AuthBackend? authBackend,
    bool hasCompletedOnboarding = false,
    CustomerAccount? currentUser,
    SessionStore? store,
  })  : _authBackend = authBackend ?? LocalAuthBackend(store: store),
        // ignore: prefer_initializing_formals
        _hasCompletedOnboarding = hasCompletedOnboarding,
        // ignore: prefer_initializing_formals
        _currentUser = currentUser,
        // ignore: prefer_initializing_formals
        _store = store,
        _rememberMe = store?.rememberMe ?? false,
        _rememberedEmail = store?.rememberedEmail;

  final AuthBackend _authBackend;
  final SessionStore? _store;
  bool _hasCompletedOnboarding;
  CustomerAccount? _currentUser;
  bool _rememberMe;
  String? _rememberedEmail;

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  CustomerAccount? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get rememberMe => _rememberMe;
  String? get rememberedEmail => _rememberedEmail;

  List<WashBooking> get bookings => _currentUser?.bookings ?? const [];

  void completeOnboarding() {
    if (_hasCompletedOnboarding) return;
    _markOnboardingCompleted();
    notifyListeners();
  }

  /// Restores a remembered authenticated session (if any).
  Future<void> restoreSession() async {
    final store = _store;
    if (store == null) return;
    _rememberMe = store.rememberMe;
    _rememberedEmail = store.rememberedEmail;
    final userId = store.currentUserId;
    if (!_rememberMe || userId == null || userId.isEmpty) {
      return;
    }
    final account = await _authBackend.getAccountById(userId);
    if (account != null) {
      _currentUser = account;
      _hasCompletedOnboarding = true;
      notifyListeners();
    } else {
      await store.clearCurrentUserId();
    }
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
    await _persistSignedInUser(account.id);
    notifyListeners();
    return account;
  }

  Future<CustomerAccount> signInCustomer({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final account = await _authBackend.signIn(
      email: email,
      password: password,
    );
    _markOnboardingCompleted();
    _currentUser = account;
    _rememberMe = rememberMe;
    _rememberedEmail = email.trim();
    final store = _store;
    if (store != null) {
      await store.saveRememberMe(rememberMe);
      if (rememberMe) {
        await store.saveRememberedEmail(_rememberedEmail!);
        await store.saveCurrentUserId(account.id);
      } else {
        await store.clearRememberedEmail();
        await store.clearCurrentUserId();
      }
    }
    notifyListeners();
    return account;
  }

  Future<void> resetPassword({
    required String email,
    required String phone,
    required String newPassword,
  }) {
    return _authBackend.resetPassword(
      email: email,
      phone: phone,
      newPassword: newPassword,
    );
  }

  Future<void> updateProfile({required String name, required String phone}) async {
    final user = _requireCurrentUser('update your profile');
    _currentUser = await _authBackend.updateProfile(
      userId: user.id,
      name: name,
      phone: phone,
    );
    notifyListeners();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _requireCurrentUser('change your password');
    await _authBackend.changePassword(
      userId: user.id,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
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

  Future<void> refreshCurrentUser() async {
    final user = _currentUser;
    if (user == null) return;
    final fresh = await _authBackend.getAccountById(user.id);
    if (fresh != null) {
      _currentUser = fresh;
      notifyListeners();
    }
  }

  Future<void> updateBookingStatus({
    required String confirmationCode,
    required String status,
  }) async {
    final user = _requireCurrentUser('view booking updates');
    _currentUser = await _authBackend.updateBookingStatus(
      userId: user.id,
      confirmationCode: confirmationCode,
      status: status,
    );
    notifyListeners();
  }

  Future<List<AppNotification>> getNotifications() async {
    final user = _requireCurrentUser('view notifications');
    return _authBackend.getNotifications(user.id);
  }

  Future<void> markNotificationRead(String notificationId) async {
    final user = _requireCurrentUser('view notifications');
    await _authBackend.markNotificationRead(userId: user.id, notificationId: notificationId);
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    final user = _requireCurrentUser('view notifications');
    await _authBackend.markAllNotificationsRead(user.id);
    notifyListeners();
  }

  Future<int> unreadNotificationCount() async {
    final user = _currentUser;
    if (user == null) return 0;
    final items = await _authBackend.getNotifications(user.id);
    return items.where((n) => !n.isRead).length;
  }

  Future<SupportRequest> submitSupportRequest({
    required String type,
    required String subject,
    required String message,
  }) async {
    final user = _requireCurrentUser('contact support');
    final req = await _authBackend.submitSupportRequest(
      userId: user.id,
      type: type,
      subject: subject,
      message: message,
    );
    notifyListeners();
    return req;
  }

  Future<List<SupportRequest>> getSupportRequests() async {
    final user = _requireCurrentUser('view support requests');
    return _authBackend.getSupportRequests(user.id);
  }

  // ---- Admin-only (role-guarded) ----
  void _requireAdmin() {
    final user = _requireCurrentUser('access admin features');
    if (!user.isAdmin) {
      throw const AuthException(AuthErrorCode.invalidInput, 'Admin access required.');
    }
  }

  Future<List<CustomerAccount>> adminListCustomers() async {
    _requireAdmin();
    return _authBackend.adminListCustomers(_currentUser!.id);
  }

  Future<List<WashBooking>> adminListAllBookings() async {
    _requireAdmin();
    return _authBackend.adminListAllBookings(_currentUser!.id);
  }

  Future<List<PaymentOrder>> adminListPaymentRecords() async {
    _requireAdmin();
    return _authBackend.adminListPaymentRecords(_currentUser!.id);
  }

  Future<Map<String, dynamic>> adminBusinessStats() async {
    _requireAdmin();
    return _authBackend.adminBusinessStats(_currentUser!.id);
  }

  Future<void> adminUpdateBookingStatus({
    required String customerUserId,
    required String confirmationCode,
    required String status,
  }) async {
    _requireAdmin();
    await _authBackend.adminUpdateBookingStatus(
      adminUserId: _currentUser!.id,
      customerUserId: customerUserId,
      confirmationCode: confirmationCode,
      status: status,
    );
    notifyListeners();
  }

  Future<List<CarWashService>> adminFetchServices() async {
    _requireAdmin();
    return defaultServiceBackend.fetchServices();
  }

  Future<void> adminUpsertService(CarWashService service) async {
    _requireAdmin();
    await defaultServiceBackend.upsertService(service);
    notifyListeners();
  }

  Future<void> adminDeleteService(String serviceId) async {
    _requireAdmin();
    await defaultServiceBackend.deleteService(serviceId);
    notifyListeners();
  }

  Future<List<BookingSlotAvailability>> getAvailability({
    required DateTime date,
    required List<String> slots,
  }) {
    return _authBackend.getAvailability(date: date, slots: slots);
  }

  Future<PricingBreakdown> quotePrice({
    required CarWashService service,
    String? couponCode,
  }) {
    return _authBackend.quotePrice(service: service, couponCode: couponCode);
  }

  Future<PaymentOrder> createPaymentOrder({
    required String userId,
    required int amountInr,
    required String description,
  }) {
    return _authBackend.createPaymentOrder(
      userId: userId,
      amountInr: amountInr,
      description: description,
    );
  }

  Future<PaymentOrder> verifyPayment({
    required String userId,
    required PaymentVerification verification,
  }) {
    return _authBackend.verifyPayment(userId: userId, verification: verification);
  }

  String createGatewaySignature({
    required String orderId,
    required String paymentId,
    required PaymentStatus status,
    required int amountInr,
  }) {
    return _authBackend.createGatewaySignature(
      orderId: orderId,
      paymentId: paymentId,
      status: status,
      amountInr: amountInr,
    );
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    final user = _currentUser;
    if (user == null) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'Please sign in to manage your vehicles.',
      );
    }
    _currentUser = await _authBackend.addVehicle(userId: user.id, vehicle: vehicle);
    notifyListeners();
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    final user = _currentUser;
    if (user == null) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'Please sign in to manage your vehicles.',
      );
    }
    _currentUser =
        await _authBackend.updateVehicle(userId: user.id, vehicle: vehicle);
    notifyListeners();
  }

  Future<void> deleteVehicle(String vehicleId) async {
    final user = _currentUser;
    if (user == null) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'Please sign in to manage your vehicles.',
      );
    }
    _currentUser =
        await _authBackend.deleteVehicle(userId: user.id, vehicleId: vehicleId);
    notifyListeners();
  }

  Future<void> addAddress(ServiceAddress address) async {
    final user = _requireCurrentUser('manage your addresses');
    _currentUser = await _authBackend.addAddress(userId: user.id, address: address);
    notifyListeners();
  }

  Future<void> updateAddress(ServiceAddress address) async {
    final user = _requireCurrentUser('manage your addresses');
    _currentUser =
        await _authBackend.updateAddress(userId: user.id, address: address);
    notifyListeners();
  }

  Future<void> deleteAddress(String addressId) async {
    final user = _requireCurrentUser('manage your addresses');
    _currentUser =
        await _authBackend.deleteAddress(userId: user.id, addressId: addressId);
    notifyListeners();
  }

  Future<void> selectAddress(String addressId) async {
    final user = _requireCurrentUser('select an address');
    _currentUser =
        await _authBackend.selectAddress(userId: user.id, addressId: addressId);
    notifyListeners();
  }

  CustomerAccount _requireCurrentUser(String action) {
    final user = _currentUser;
    if (user == null) {
      throw AuthException(
        AuthErrorCode.invalidCredentials,
        'Please sign in to $action.',
      );
    }
    return user;
  }

  /// Clears the active user session and any persisted session identifiers.
  Future<void> signOut() async {
    _currentUser = null;
    final store = _store;
    if (store != null) {
      await store.clearCurrentUserId();
      if (!_rememberMe) {
        await store.clearRememberedEmail();
      }
    }
    notifyListeners();
  }

  Future<void> _persistSignedInUser(String userId) async {
    final store = _store;
    if (store == null) return;
    // Registration signs the user in for this session; remember-me preference
    // remains whatever the user last chose.
    if (_rememberMe) {
      await store.saveCurrentUserId(userId);
    }
  }

  void _markOnboardingCompleted() {
    if (_hasCompletedOnboarding) return;
    _hasCompletedOnboarding = true;
    _store?.saveOnboardingCompleted(true);
  }
}
