import 'dart:convert';
import 'dart:math';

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
import 'package:shineon_car_wash/services/session_store.dart';

enum AuthErrorCode {
  duplicateEmail,
  duplicatePhone,
  invalidCredentials,
  weakPassword,
  invalidInput,
  accountNotFound,
}

class AuthException implements Exception {
  const AuthException(this.code, this.message);

  final AuthErrorCode code;
  final String message;

  @override
  String toString() => message;
}

/// Abstract backend contract for customer authentication & unique account storage.
abstract class AuthBackend {
  Future<CustomerAccount> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  Future<CustomerAccount> signIn({
    required String email,
    required String password,
  });

  Future<CustomerAccount> addBooking({
    required String userId,
    required WashBooking booking,
  });

  Future<CustomerAccount> updateBookingStatus({
    required String userId,
    required String confirmationCode,
    required String status,
  });

  Future<List<BookingSlotAvailability>> getAvailability({
    required DateTime date,
    required List<String> slots,
  });

  Future<PricingBreakdown> quotePrice({
    required CarWashService service,
    String? couponCode,
  });

  Future<List<AppNotification>> getNotifications(String userId);
  Future<void> markNotificationRead({required String userId, required String notificationId});
  Future<void> markAllNotificationsRead(String userId);

  Future<SupportRequest> submitSupportRequest({
    required String userId,
    required String type,
    required String subject,
    required String message,
  });
  Future<List<SupportRequest>> getSupportRequests(String userId);

  // Admin-only operations (caller must be authorised admin).
  Future<List<CustomerAccount>> adminListCustomers(String adminUserId);
  Future<List<WashBooking>> adminListAllBookings(String adminUserId);
  Future<List<PaymentOrder>> adminListPaymentRecords(String adminUserId);
  Future<Map<String, dynamic>> adminBusinessStats(String adminUserId);
  Future<CustomerAccount> adminUpdateBookingStatus({
    required String adminUserId,
    required String customerUserId,
    required String confirmationCode,
    required String status,
  });

  Future<PaymentOrder> createPaymentOrder({
    required String userId,
    required int amountInr,
    required String description,
  });

  Future<PaymentOrder> verifyPayment({
    required String userId,
    required PaymentVerification verification,
  });

  String createGatewaySignature({
    required String orderId,
    required String paymentId,
    required PaymentStatus status,
    required int amountInr,
  });

  /// Restores a previously authenticated user by id (for "remember me" sessions).
  Future<CustomerAccount?> getAccountById(String userId);

  /// Resets a password after verifying account ownership details.
  Future<void> resetPassword({
    required String email,
    required String phone,
    required String newPassword,
  });

  Future<CustomerAccount> updateProfile({
    required String userId,
    required String name,
    required String phone,
  });

  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });

  Future<CustomerAccount> addVehicle({
    required String userId,
    required Vehicle vehicle,
  });

  Future<CustomerAccount> updateVehicle({
    required String userId,
    required Vehicle vehicle,
  });

  Future<CustomerAccount> deleteVehicle({
    required String userId,
    required String vehicleId,
  });

  Future<CustomerAccount> addAddress({
    required String userId,
    required ServiceAddress address,
  });

  Future<CustomerAccount> updateAddress({
    required String userId,
    required ServiceAddress address,
  });

  Future<CustomerAccount> deleteAddress({
    required String userId,
    required String addressId,
  });

  Future<CustomerAccount> selectAddress({
    required String userId,
    required String addressId,
  });
}

/// Secure local authentication backend using per-user salted password hashes
/// and strict email/phone uniqueness enforcement.
///
/// Replace or wrap with an HTTP/Firebase/Supabase [AuthBackend] implementation
/// when connecting to a remote server.
class LocalAuthBackend implements AuthBackend {
  LocalAuthBackend({SessionStore? store})
      // ignore: prefer_initializing_formals
      : _store = store {
    _restoreFromStore();
  }

  final SessionStore? _store;
  final Map<String, _StoredUser> _usersById = {};
  final Map<String, String> _idByEmail = {};
  final Map<String, String> _idByPhone = {};
  final Random _random = Random.secure();
  int _counter = 0;

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static String normalizePhone(String phone) =>
      phone.replaceAll(RegExp(r'[^\d+]'), '');

  @override
  Future<CustomerAccount> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    // Yield microtask to simulate async backend verification without artificial delay.
    await Future<void>.value();

    final cleanName = name.trim();
    final cleanEmail = normalizeEmail(email);
    final cleanPhone = normalizePhone(phone);

    if (cleanName.length < 2 || cleanEmail.isEmpty || cleanPhone.length < 7) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Please provide a valid name, email address, and phone number.',
      );
    }

    if (!_isStrongPassword(password)) {
      throw const AuthException(
        AuthErrorCode.weakPassword,
        'Password must be at least 8 characters and include both a letter and a number.',
      );
    }

    if (_idByEmail.containsKey(cleanEmail)) {
      throw const AuthException(
        AuthErrorCode.duplicateEmail,
        'An account with this email already exists. Please sign in instead.',
      );
    }

    if (_idByPhone.containsKey(cleanPhone)) {
      throw const AuthException(
        AuthErrorCode.duplicatePhone,
        'This phone number is already registered to another ShineOn account.',
      );
    }

    _counter += 1;
    final userId = 'usr_${DateTime.now().microsecondsSinceEpoch}_$_counter';
    final salt = _generateSalt();
    final passwordHash = _hashPassword(password, salt);

    // Every new customer starts with completely empty personal data.
    final account = CustomerAccount(
      id: userId,
      name: cleanName,
      email: cleanEmail,
      phone: phone.trim(),
      createdAt: DateTime.now(),
      bookings: const [],
      vehicles: const [],
      preferredLocation: null,
    );

    _usersById[userId] = _StoredUser(
      account: account,
      salt: salt,
      passwordHash: passwordHash,
    );
    _idByEmail[cleanEmail] = userId;
    _idByPhone[cleanPhone] = userId;
    await _persistState();

    return account;
  }

  @override
  Future<CustomerAccount> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.value();

    final cleanEmail = normalizeEmail(email);
    final userId = _idByEmail[cleanEmail];
    if (userId == null) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'No account found for that email, or the password is incorrect.',
      );
    }

    final stored = _usersById[userId]!;
    final candidateHash = _hashPassword(password, stored.salt);
    if (!_constantTimeEquals(candidateHash, stored.passwordHash)) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'No account found for that email, or the password is incorrect.',
      );
    }

    return stored.account;
  }

  @override
  Future<CustomerAccount?> getAccountById(String userId) async {
    await Future<void>.value();
    return _usersById[userId]?.account;
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String phone,
    required String newPassword,
  }) async {
    await Future<void>.value();

    final cleanEmail = normalizeEmail(email);
    final cleanPhone = normalizePhone(phone);
    final userId = _idByEmail[cleanEmail];
    if (userId == null) {
      throw const AuthException(
        AuthErrorCode.accountNotFound,
        'We could not find an account matching those details.',
      );
    }

    final stored = _usersById[userId]!;
    final storedPhone = normalizePhone(stored.account.phone);
    if (storedPhone != cleanPhone) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'The details provided do not match our records.',
      );
    }

    if (!_isStrongPassword(newPassword)) {
      throw const AuthException(
        AuthErrorCode.weakPassword,
        'Password must be at least 8 characters and include both a letter and a number.',
      );
    }

    final newSalt = _generateSalt();
    final newHash = _hashPassword(newPassword, newSalt);
    _usersById[userId] = _StoredUser(
      account: stored.account,
      salt: newSalt,
      passwordHash: newHash,
    );
    await _persistState();
  }

  static const int _slotCapacity = 2;
  static const int _doorstepServiceFee = 149; // INR doorstep convenience fee

  final Map<String, _PaymentRecord> _paymentsByOrderId = {};
  final Set<String> _processedPaymentIds = {};
  final Map<String, List<AppNotification>> _notificationsByUserId = {};
  final Map<String, List<SupportRequest>> _supportRequestsByUserId = {};
  late final String _paymentSecret = _generateSalt();

  static final Map<String, _Coupon> _coupons = {
    'SHINE10': _Coupon(
      code: 'SHINE10',
      description: '10% off your wash',
      percentOff: 10,
      expiresAt: DateTime(2027, 6, 30, 23, 59, 59),
    ),
    'FIRSTWASH': _Coupon(
      code: 'FIRSTWASH',
      description: '₹100 off your first wash',
      flatOff: 100,
      expiresAt: DateTime(2027, 12, 31, 23, 59, 59),
    ),
    'EXPIRED20': _Coupon(
      code: 'EXPIRED20',
      description: '20% off (expired)',
      percentOff: 20,
      expiresAt: DateTime(2026, 1, 1, 0, 0, 0),
    ),
  };

  @override
  Future<PricingBreakdown> quotePrice({
    required CarWashService service,
    String? couponCode,
  }) async {
    await Future<void>.value();
    final packagePrice = service.price;
    final additionalCharges = _doorstepServiceFee;
    final normalizedCode = couponCode?.trim().toUpperCase();
    var discount = 0;
    String? description;
    String? appliedCode;

    if (normalizedCode != null && normalizedCode.isNotEmpty) {
      final coupon = _coupons[normalizedCode];
      if (coupon == null) {
        throw const AuthException(
          AuthErrorCode.invalidInput,
          'Invalid coupon code. Please check and try again.',
        );
      }
      if (DateTime.now().isAfter(coupon.expiresAt)) {
        throw const AuthException(
          AuthErrorCode.invalidInput,
          'This coupon has expired.',
        );
      }
      discount = coupon.discountFor(packagePrice);
      if (discount > packagePrice + additionalCharges) {
        discount = packagePrice + additionalCharges;
      }
      description = coupon.description;
      appliedCode = coupon.code;
    }

    final total = packagePrice + additionalCharges - discount;
    return PricingBreakdown(
      packagePrice: packagePrice,
      additionalCharges: additionalCharges,
      discount: discount,
      total: total < 0 ? 0 : total,
      couponCode: appliedCode,
      couponDescription: description,
    );
  }

  @override
  Future<PaymentOrder> createPaymentOrder({
    required String userId,
    required int amountInr,
    required String description,
  }) async {
    await Future<void>.value();
    _requireUser(userId);
    if (amountInr <= 0) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Invalid payment amount.',
      );
    }
    _counter += 1;
    final orderId = 'order_${DateTime.now().microsecondsSinceEpoch}_$_counter';
    final order = PaymentOrder(
      orderId: orderId,
      amountInr: amountInr,
      currency: 'INR',
      description: description,
      status: PaymentStatus.created,
    );
    _paymentsByOrderId[orderId] = _PaymentRecord(
      userId: userId,
      amountInr: amountInr,
      status: PaymentStatus.created,
    );
    return order;
  }

  String _paymentSignature({
    required String orderId,
    required String paymentId,
    required String status,
    required int amountInr,
  }) {
    final payload = '$orderId|$paymentId|$status|$amountInr|$_paymentSecret';
    return base64UrlEncode(_sha256Bytes(utf8.encode(payload)));
  }

  @override
  Future<PaymentOrder> verifyPayment({
    required String userId,
    required PaymentVerification verification,
  }) async {
    await Future<void>.value();
    _requireUser(userId);
    final record = _paymentsByOrderId[verification.orderId];
    if (record == null || record.userId != userId) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Payment order could not be verified.',
      );
    }

    // Duplicate/cancel/failure handling.
    if (_processedPaymentIds.contains(verification.paymentId)) {
      if (record.status == PaymentStatus.success &&
          record.paymentId == verification.paymentId) {
        return PaymentOrder(
          orderId: verification.orderId,
          amountInr: record.amountInr,
          currency: 'INR',
          description: 'ShineOn booking payment',
          status: PaymentStatus.success,
        );
      }
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Duplicate payment transaction detected. No duplicate charge was applied.',
      );
    }

    final expectedSignature = _paymentSignature(
      orderId: verification.orderId,
      paymentId: verification.paymentId,
      status: verification.status.name,
      amountInr: record.amountInr,
    );
    if (!_constantTimeEquals(expectedSignature, verification.signature)) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Payment verification failed. The payment response could not be trusted.',
      );
    }

    if (verification.status == PaymentStatus.cancelled) {
      _paymentsByOrderId[verification.orderId] =
          record.copyWith(status: PaymentStatus.cancelled, paymentId: verification.paymentId);
      return PaymentOrder(
        orderId: verification.orderId,
        amountInr: record.amountInr,
        currency: 'INR',
        description: 'ShineOn booking payment',
        status: PaymentStatus.cancelled,
      );
    }

    if (verification.status == PaymentStatus.failed) {
      _paymentsByOrderId[verification.orderId] =
          record.copyWith(status: PaymentStatus.failed, paymentId: verification.paymentId);
      return PaymentOrder(
        orderId: verification.orderId,
        amountInr: record.amountInr,
        currency: 'INR',
        description: 'ShineOn booking payment',
        status: PaymentStatus.failed,
      );
    }

    if (verification.status != PaymentStatus.success) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Unsupported payment status.',
      );
    }

    _processedPaymentIds.add(verification.paymentId);
    _paymentsByOrderId[verification.orderId] = record.copyWith(
      status: PaymentStatus.success,
      paymentId: verification.paymentId,
      method: verification.method,
    );

    return PaymentOrder(
      orderId: verification.orderId,
      amountInr: record.amountInr,
      currency: 'INR',
      description: 'ShineOn booking payment',
      status: PaymentStatus.success,
    );
  }

  /// Exposed for the local gateway adapter to create a verifiable response.
  @override
  String createGatewaySignature({
    required String orderId,
    required String paymentId,
    required PaymentStatus status,
    required int amountInr,
  }) {
    return _paymentSignature(
      orderId: orderId,
      paymentId: paymentId,
      status: status.name,
      amountInr: amountInr,
    );
  }

  Future<void> _notify({
    required String userId,
    required String title,
    required String message,
    required String type,
    String? bookingId,
  }) async {
    final list = [...(_notificationsByUserId[userId] ?? const <AppNotification>[])];
    list.insert(
      0,
      AppNotification(
        id: 'ntf_${DateTime.now().microsecondsSinceEpoch}_${list.length + 1}',
        userId: userId,
        title: title,
        message: message,
        type: type,
        createdAt: DateTime.now(),
        bookingId: bookingId,
      ),
    );
    _notificationsByUserId[userId] = list;
  }

  @override
  Future<List<AppNotification>> getNotifications(String userId) async {
    await Future<void>.value();
    _requireUser(userId);
    final list = _notificationsByUserId[userId] ?? const <AppNotification>[];
    return List<AppNotification>.unmodifiable(list);
  }

  @override
  Future<void> markNotificationRead({required String userId, required String notificationId}) async {
    _requireUser(userId);
    final list = _notificationsByUserId[userId] ?? const <AppNotification>[];
    _notificationsByUserId[userId] = [
      for (final n in list) n.id == notificationId ? n.copyWith(isRead: true) : n,
    ];
    await _persistState();
  }

  @override
  Future<void> markAllNotificationsRead(String userId) async {
    _requireUser(userId);
    final list = _notificationsByUserId[userId] ?? const <AppNotification>[];
    _notificationsByUserId[userId] = [for (final n in list) n.copyWith(isRead: true)];
    await _persistState();
  }

  @override
  Future<SupportRequest> submitSupportRequest({
    required String userId,
    required String type,
    required String subject,
    required String message,
  }) async {
    final stored = _requireUser(userId);
    const allowed = {'Complaint', 'Question', 'Feedback'};
    final cleanType = allowed.contains(type) ? type : 'Question';
    final cleanSubject = subject.trim();
    final cleanMessage = message.trim();
    if (cleanSubject.length < 3 || cleanMessage.length < 10) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Please provide a subject and a bit more detail so we can help.',
      );
    }
    final request = SupportRequest(
      id: 'sup_${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      type: cleanType,
      subject: cleanSubject,
      message: cleanMessage,
      createdAt: DateTime.now(),
      contactEmail: stored.account.email,
      contactPhone: stored.account.phone,
    );
    final list = [...(_supportRequestsByUserId[userId] ?? const <SupportRequest>[])];
    list.insert(0, request);
    _supportRequestsByUserId[userId] = list;
    await _notify(
      userId: userId,
      title: 'Support request received',
      message: 'We received your $cleanType: "$cleanSubject". Our team will get back to you soon.',
      type: 'confirmation',
    );
    await _persistState();
    return request;
  }

  @override
  Future<List<SupportRequest>> getSupportRequests(String userId) async {
    await Future<void>.value();
    _requireUser(userId);
    return List<SupportRequest>.unmodifiable(_supportRequestsByUserId[userId] ?? const <SupportRequest>[]);
  }

  @override
  Future<List<BookingSlotAvailability>> getAvailability({
    required DateTime date,
    required List<String> slots,
  }) async {
    await Future<void>.value();
    final now = DateTime.now();
    return slots.map((time) {
      final remaining = _remainingForSlot(date: date, time: time);
      final slotDateTime = _slotDateTime(date, time);
      final isPast = slotDateTime != null && slotDateTime.isBefore(now);
      return BookingSlotAvailability(time: time, remaining: remaining, isPast: isPast);
    }).toList();
  }

  int _remainingForSlot({required DateTime date, required String time}) {
    var count = 0;
    for (final stored in _usersById.values) {
      for (final booking in stored.account.bookings) {
        if (_isSameDay(booking.date, date) && booking.timeSlot == time) {
          count++;
        }
      }
    }
    final remaining = _slotCapacity - count;
    return remaining < 0 ? 0 : remaining;
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  DateTime? _slotDateTime(DateTime date, String time) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$').firstMatch(time.trim());
    if (match == null) return null;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final period = match.group(3)!;
    if (period == 'AM') {
      if (hour == 12) hour = 0;
    } else {
      if (hour != 12) hour += 12;
    }
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  @override
  Future<CustomerAccount> updateProfile({
    required String userId,
    required String name,
    required String phone,
  }) async {
    await Future<void>.value();
    final stored = _requireUser(userId);
    final cleanName = name.trim();
    final cleanPhone = normalizePhone(phone);
    if (cleanName.length < 2 || cleanPhone.length < 7) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Please provide a valid name and phone number.',
      );
    }
    final existingPhoneOwner = _idByPhone[cleanPhone];
    if (existingPhoneOwner != null && existingPhoneOwner != userId) {
      throw const AuthException(
        AuthErrorCode.duplicatePhone,
        'This phone number is already registered to another ShineOn account.',
      );
    }
    final oldPhone = normalizePhone(stored.account.phone);
    _idByPhone.remove(oldPhone);
    _idByPhone[cleanPhone] = userId;
    final updated = stored.account.copyWith(name: cleanName, phone: phone.trim());
    return _saveAccount(userId, updated, stored);
  }

  @override
  Future<void> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future<void>.value();
    final stored = _requireUser(userId);
    final currentHash = _hashPassword(currentPassword, stored.salt);
    if (!_constantTimeEquals(currentHash, stored.passwordHash)) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'Current password is incorrect.',
      );
    }
    if (!_isStrongPassword(newPassword)) {
      throw const AuthException(
        AuthErrorCode.weakPassword,
        'New password must be at least 8 characters and include both a letter and a number.',
      );
    }
    final newSalt = _generateSalt();
    final newHash = _hashPassword(newPassword, newSalt);
    _usersById[userId] = _StoredUser(
      account: stored.account,
      salt: newSalt,
      passwordHash: newHash,
    );
    await _persistState();
  }

  @override
  Future<CustomerAccount> addBooking({
    required String userId,
    required WashBooking booking,
  }) async {
    final stored = _usersById[userId];
    if (stored == null) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'Your session could not be verified. Please sign in again.',
      );
    }
    if (booking.customerId.isNotEmpty && booking.customerId != userId) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Booking does not belong to the authenticated customer.',
      );
    }

    final slotDateTime = _slotDateTime(booking.date, booking.timeSlot);
    if (slotDateTime != null && slotDateTime.isBefore(DateTime.now())) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'This time slot has already passed. Please choose another slot.',
      );
    }

    final remaining = _remainingForSlot(date: booking.date, time: booking.timeSlot);
    if (remaining <= 0) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'This time slot is fully booked. Please choose another available slot.',
      );
    }

    // Prevent duplicate booking submissions.
    final alreadyExists = stored.account.bookings.any(
      (b) => b.confirmationCode == booking.confirmationCode,
    );
    if (alreadyExists) {
      return stored.account;
    }

    // Verify final pricing on backend to prevent incorrect payment amounts.
    final expected = await quotePrice(
      service: booking.service,
      couponCode: booking.couponCode,
    );
    if (booking.packagePrice != expected.packagePrice ||
        booking.additionalCharges != expected.additionalCharges ||
        booking.discount != expected.discount ||
        booking.totalAmount != expected.total) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Booking price could not be verified. Please review the pricing and try again.',
      );
    }

    final bookingWithOwner =
        booking.customerId.isEmpty ? booking.copyWith(customerId: userId) : booking;

    final updatedAccount = stored.account.copyWith(
      bookings: [bookingWithOwner, ...stored.account.bookings],
    );
    _usersById[userId] = _StoredUser(
      account: updatedAccount,
      salt: stored.salt,
      passwordHash: stored.passwordHash,
    );
    await _notify(
      userId: userId,
      title: 'Booking confirmed',
      message: 'Your ${bookingWithOwner.service.name} booking (${bookingWithOwner.confirmationCode}) is confirmed for ${bookingWithOwner.timeSlot}.',
      type: 'confirmation',
      bookingId: bookingWithOwner.confirmationCode,
    );
    if (bookingWithOwner.paymentStatus.toLowerCase().contains('paid')) {
      await _notify(
        userId: userId,
        title: 'Payment received',
        message: 'Payment of ₹${bookingWithOwner.totalAmount > 0 ? bookingWithOwner.totalAmount : bookingWithOwner.service.price} was verified for ${bookingWithOwner.confirmationCode}.',
        type: 'payment',
        bookingId: bookingWithOwner.confirmationCode,
      );
    }
    await _persistState();
    return updatedAccount;
  }

  @override
  Future<CustomerAccount> updateBookingStatus({
    required String userId,
    required String confirmationCode,
    required String status,
  }) async {
    final stored = _requireUser(userId);
    const allowed = {'Pending', 'Confirmed', 'Assigned', 'In Progress', 'Completed', 'Cancelled'};
    if (!allowed.contains(status)) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Invalid booking status.',
      );
    }
    final exists = stored.account.bookings.any((b) => b.confirmationCode == confirmationCode);
    if (!exists) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Booking not found.',
      );
    }
    final bookings = [
      for (final b in stored.account.bookings)
        if (b.confirmationCode == confirmationCode) b.copyWith(status: status) else b,
    ];
    final updated = stored.account.copyWith(bookings: bookings);
    final saved = await _saveAccount(userId, updated, stored);

    if (status == 'Cancelled') {
      await _notify(
        userId: userId,
        title: 'Booking cancelled',
        message: 'Booking $confirmationCode was cancelled.',
        type: 'cancellation',
        bookingId: confirmationCode,
      );
    } else if (status == 'Completed') {
      await _notify(
        userId: userId,
        title: 'Service completed',
        message: 'Your ShineOn service for booking $confirmationCode is completed.',
        type: 'completion',
        bookingId: confirmationCode,
      );
    } else {
      await _notify(
        userId: userId,
        title: 'Booking update',
        message: 'Booking $confirmationCode status is now $status.',
        type: 'confirmation',
        bookingId: confirmationCode,
      );
    }
    await _persistState();
    return saved;
  }

  @override
  Future<CustomerAccount> addVehicle({
    required String userId,
    required Vehicle vehicle,
  }) async {
    final stored = _requireUser(userId);
    _validateVehicle(vehicle);
    final updated = stored.account.copyWith(
      vehicles: [...stored.account.vehicles, vehicle],
    );
    return _saveAccount(userId, updated, stored);
  }

  @override
  Future<CustomerAccount> updateVehicle({
    required String userId,
    required Vehicle vehicle,
  }) async {
    final stored = _requireUser(userId);
    _validateVehicle(vehicle);
    final exists = stored.account.vehicles.any((v) => v.id == vehicle.id);
    if (!exists) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'The selected vehicle could not be found.',
      );
    }
    final updated = stored.account.copyWith(
      vehicles: [
        for (final v in stored.account.vehicles)
          if (v.id == vehicle.id) vehicle else v,
      ],
    );
    return _saveAccount(userId, updated, stored);
  }

  @override
  Future<CustomerAccount> deleteVehicle({
    required String userId,
    required String vehicleId,
  }) async {
    final stored = _requireUser(userId);
    final updated = stored.account.copyWith(
      vehicles: stored.account.vehicles.where((v) => v.id != vehicleId).toList(),
    );
    return _saveAccount(userId, updated, stored);
  }

  @override
  Future<CustomerAccount> addAddress({
    required String userId,
    required ServiceAddress address,
  }) async {
    final stored = _requireUser(userId);
    _validateAddress(address);
    final addresses = [...stored.account.addresses, address];
    final selectedId = stored.account.selectedAddressId ?? address.id;
    final updated = stored.account.copyWith(
      addresses: addresses,
      selectedAddressId: selectedId,
      preferredLocation: _selectedAddressSummary(addresses, selectedId),
    );
    return _saveAccount(userId, updated, stored);
  }

  @override
  Future<CustomerAccount> updateAddress({
    required String userId,
    required ServiceAddress address,
  }) async {
    final stored = _requireUser(userId);
    _validateAddress(address);
    final exists = stored.account.addresses.any((a) => a.id == address.id);
    if (!exists) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'The selected address could not be found.',
      );
    }
    final addresses = [
      for (final a in stored.account.addresses)
        if (a.id == address.id) address else a,
    ];
    final selectedId = stored.account.selectedAddressId;
    final updated = stored.account.copyWith(
      addresses: addresses,
      preferredLocation: _selectedAddressSummary(addresses, selectedId),
    );
    return _saveAccount(userId, updated, stored);
  }

  @override
  Future<CustomerAccount> deleteAddress({
    required String userId,
    required String addressId,
  }) async {
    final stored = _requireUser(userId);
    final addresses =
        stored.account.addresses.where((a) => a.id != addressId).toList();
    var selectedId = stored.account.selectedAddressId;
    if (selectedId == addressId) {
      selectedId = addresses.isNotEmpty ? addresses.first.id : null;
    }
    final updated = stored.account.copyWith(
      addresses: addresses,
      selectedAddressId: selectedId,
      preferredLocation: _selectedAddressSummary(addresses, selectedId),
    );
    return _saveAccount(userId, updated, stored);
  }

  @override
  Future<CustomerAccount> selectAddress({
    required String userId,
    required String addressId,
  }) async {
    final stored = _requireUser(userId);
    final exists = stored.account.addresses.any((a) => a.id == addressId);
    if (!exists) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'The selected address could not be found.',
      );
    }
    final updated = stored.account.copyWith(
      selectedAddressId: addressId,
      preferredLocation:
          _selectedAddressSummary(stored.account.addresses, addressId),
    );
    return _saveAccount(userId, updated, stored);
  }

  void _validateAddress(ServiceAddress address) {
    if (address.houseNumber.trim().isEmpty ||
        address.street.trim().isEmpty ||
        address.city.trim().isEmpty ||
        address.pincode.trim().isEmpty) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Please complete the required address fields.',
      );
    }
    final pin = address.pincode.trim();
    if (pin.length < 4 || pin.length > 10) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Please enter a valid pincode.',
      );
    }
  }

  String? _selectedAddressSummary(List<ServiceAddress> addresses, String? id) {
    for (final a in addresses) {
      if (a.id == id) return a.summary;
    }
    return null;
  }

  _StoredUser _requireUser(String userId) {
    final stored = _usersById[userId];
    if (stored == null) {
      throw const AuthException(
        AuthErrorCode.invalidCredentials,
        'Your session could not be verified. Please sign in again.',
      );
    }
    return stored;
  }

  _StoredUser _requireAdmin(String userId) {
    final stored = _requireUser(userId);
    if (!stored.account.isAdmin) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Admin access required.',
      );
    }
    return stored;
  }

  @override
  Future<List<CustomerAccount>> adminListCustomers(String adminUserId) async {
    await Future<void>.value();
    _requireAdmin(adminUserId);
    final customers = _usersById.values
        .map((u) => u.account)
        .where((a) => !a.isAdmin)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<CustomerAccount>.unmodifiable(customers);
  }

  @override
  Future<List<WashBooking>> adminListAllBookings(String adminUserId) async {
    await Future<void>.value();
    _requireAdmin(adminUserId);
    final all = <WashBooking>[];
    for (final u in _usersById.values) {
      if (u.account.isAdmin) continue;
      all.addAll(u.account.bookings);
    }
    all.sort((a, b) => b.date.compareTo(a.date));
    return List<WashBooking>.unmodifiable(all);
  }

  @override
  Future<List<PaymentOrder>> adminListPaymentRecords(String adminUserId) async {
    await Future<void>.value();
    _requireAdmin(adminUserId);
    final records = _paymentsByOrderId.entries
        .map((e) => PaymentOrder(
              orderId: e.key,
              amountInr: e.value.amountInr,
              currency: 'INR',
              description: 'ShineOn booking payment',
              status: e.value.status,
            ))
        .toList()
      ..sort((a, b) => b.orderId.compareTo(a.orderId));
    return List<PaymentOrder>.unmodifiable(records);
  }

  @override
  Future<Map<String, dynamic>> adminBusinessStats(String adminUserId) async {
    await Future<void>.value();
    _requireAdmin(adminUserId);
    final customers = _usersById.values.where((u) => !u.account.isAdmin).toList();
    final bookings = <WashBooking>[];
    for (final c in customers) {
      bookings.addAll(c.account.bookings);
    }
    final completed = bookings.where((b) => b.status == 'Completed').length;
    final upcoming = bookings.where((b) => b.status != 'Completed' && b.status != 'Cancelled').length;
    final cancelled = bookings.where((b) => b.status == 'Cancelled').length;
    final revenue = bookings
        .where((b) => b.paymentStatus.toLowerCase().contains('paid'))
        .fold<int>(0, (sum, b) => sum + (b.totalAmount > 0 ? b.totalAmount : b.service.price));
    final paidPayments = _paymentsByOrderId.values.where((p) => p.status == PaymentStatus.success).length;
    return <String, dynamic>{
      'customers': customers.length,
      'bookings': bookings.length,
      'upcoming': upcoming,
      'completed': completed,
      'cancelled': cancelled,
      'revenueInr': revenue,
      'paidPayments': paidPayments,
    };
  }

  @override
  Future<CustomerAccount> adminUpdateBookingStatus({
    required String adminUserId,
    required String customerUserId,
    required String confirmationCode,
    required String status,
  }) async {
    _requireAdmin(adminUserId);
    var ownerId = customerUserId;
    if (ownerId.isEmpty) {
      for (final entry in _usersById.entries) {
        if (entry.value.account.bookings.any((b) => b.confirmationCode == confirmationCode)) {
          ownerId = entry.key;
          break;
        }
      }
    }
    // Reuse normal validation/update path; it also notifies the customer.
    return updateBookingStatus(
      userId: ownerId,
      confirmationCode: confirmationCode,
      status: status,
    );
  }

  Future<CustomerAccount> _saveAccount(
    String userId,
    CustomerAccount updatedAccount,
    _StoredUser stored,
  ) async {
    _usersById[userId] = _StoredUser(
      account: updatedAccount,
      salt: stored.salt,
      passwordHash: stored.passwordHash,
    );
    await _persistState();
    return updatedAccount;
  }

  void _validateVehicle(Vehicle vehicle) {
    if (vehicle.type.trim().isEmpty ||
        vehicle.brand.trim().isEmpty ||
        vehicle.model.trim().isEmpty ||
        vehicle.registrationNumber.trim().isEmpty) {
      throw const AuthException(
        AuthErrorCode.invalidInput,
        'Please complete all vehicle fields.',
      );
    }
  }

  bool _isStrongPassword(String password) {
    if (password.length < 8) return false;
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    return hasLetter && hasDigit;
  }

  String _generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    // Stretched salted SHA-256 digest (pure Dart, zero external dependencies).
    var digest = _sha256Bytes(utf8.encode('$salt:$password'));
    for (var i = 0; i < 1000; i++) {
      digest = _sha256Bytes([...digest, ...utf8.encode(salt)]);
    }
    return base64UrlEncode(digest);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  void _restoreFromStore() {
    final raw = _store?.authStateJson;
    if (raw == null || raw.isEmpty) {
      _ensureAdminSeeded();
      return;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        _ensureAdminSeeded();
        return;
      }
      // Fresh-database policy: only load data from the current schema.
      final version = decoded['schemaVersion'];
      if (version != _schemaVersion) {
        _ensureAdminSeeded();
        _persistState(); // replace stale/legacy data with fresh schema
        return;
      }
      final users = decoded['users'];
      if (users is List) {
        for (final item in users) {
          if (item is! Map<String, dynamic>) continue;
          final stored = _StoredUser.fromJson(item);
          if (stored == null) continue;
          _usersById[stored.account.id] = stored;
          _idByEmail[normalizeEmail(stored.account.email)] = stored.account.id;
          _idByPhone[normalizePhone(stored.account.phone)] = stored.account.id;
        }
      }
      final notificationsRaw = decoded['notifications'];
      if (notificationsRaw is Map<String, dynamic>) {
        notificationsRaw.forEach((userId, items) {
          if (items is! List) return;
          _notificationsByUserId[userId] = [
            for (final n in items)
              if (n is Map<String, dynamic>) AppNotification.fromJson(n),
          ].whereType<AppNotification>().toList();
        });
      }
      final supportRaw = decoded['supportRequests'];
      if (supportRaw is Map<String, dynamic>) {
        supportRaw.forEach((userId, items) {
          if (items is! List) return;
          _supportRequestsByUserId[userId] = [
            for (final r in items)
              if (r is Map<String, dynamic>) SupportRequest.fromJson(r),
          ].whereType<SupportRequest>().toList();
        });
      }
      _counter = _usersById.length;
    } catch (_) {
      // Ignore corrupted local state and start fresh.
    }
    _ensureAdminSeeded();
  }

  void _ensureAdminSeeded() {
    const adminEmail = 'admin@shineon.com';
    final key = normalizeEmail(adminEmail);
    if (_idByEmail.containsKey(key)) return;
    _counter++;
    final id = 'adm_$_counter';
    final salt = _generateSalt();
    final passwordHash = _hashPassword('Admin@123', salt);
    final account = CustomerAccount(
      id: id,
      name: 'ShineOn Admin',
      email: adminEmail,
      phone: '+910000000000',
      createdAt: DateTime.now(),
      role: 'admin',
    );
    _usersById[id] = _StoredUser(account: account, salt: salt, passwordHash: passwordHash);
    _idByEmail[key] = id;
    _idByPhone[normalizePhone(account.phone)] = id;
    // Persist so admin is available on next launch.
    _persistState();
  }

  static const int _schemaVersion = 2;

  Future<void> _persistState() async {
    final store = _store;
    if (store == null) return;
    final payload = <String, dynamic>{
      'schemaVersion': _schemaVersion,
      'users': _usersById.values.map((u) => u.toJson()).toList(),
      'notifications': _notificationsByUserId.map(
        (userId, items) => MapEntry(userId, items.map((n) => n.toJson()).toList()),
      ),
      'supportRequests': _supportRequestsByUserId.map(
        (userId, items) => MapEntry(userId, items.map((r) => r.toJson()).toList()),
      ),
    };
    await store.saveAuthState(jsonEncode(payload));
  }
}

class _PaymentRecord {
  const _PaymentRecord({
    required this.userId,
    required this.amountInr,
    required this.status,
    this.paymentId,
    this.method,
  });

  final String userId;
  final int amountInr;
  final PaymentStatus status;
  final String? paymentId;
  final PaymentMethod? method;

  _PaymentRecord copyWith({
    PaymentStatus? status,
    String? paymentId,
    PaymentMethod? method,
  }) {
    return _PaymentRecord(
      userId: userId,
      amountInr: amountInr,
      status: status ?? this.status,
      paymentId: paymentId ?? this.paymentId,
      method: method ?? this.method,
    );
  }
}

class _Coupon {
  const _Coupon({
    required this.code,
    required this.description,
    required this.expiresAt,
    this.percentOff,
    this.flatOff,
  });

  final String code;
  final String description;
  final DateTime expiresAt;
  final int? percentOff;
  final int? flatOff;

  int discountFor(int packagePrice) {
    if (flatOff != null) return flatOff!;
    if (percentOff != null) {
      return ((packagePrice * percentOff!) / 100).round();
    }
    return 0;
  }
}

class _StoredUser {
  const _StoredUser({
    required this.account,
    required this.salt,
    required this.passwordHash,
  });

  final CustomerAccount account;
  final String salt;
  final String passwordHash;

  Map<String, dynamic> toJson() => {
        'salt': salt,
        'passwordHash': passwordHash,
        'account': {
          'id': account.id,
          'name': account.name,
          'email': account.email,
          'phone': account.phone,
          'createdAt': account.createdAt.toIso8601String(),
          'role': account.role,
          'bookings': account.bookings
              .map(
                (b) => {
                  'confirmationCode': b.confirmationCode,
                  'date': b.date.toIso8601String(),
                  'timeSlot': b.timeSlot,
                  'vehicle': b.vehicle,
                  'address': b.address,
                  'packagePrice': b.packagePrice,
                  'additionalCharges': b.additionalCharges,
                  'discount': b.discount,
                  'totalAmount': b.totalAmount,
                  'couponCode': b.couponCode,
                  'paymentStatus': b.paymentStatus,
                  'paymentMethod': b.paymentMethod,
                  'paymentId': b.paymentId,
                  'status': b.status,
                  'customerId': b.customerId,
                  'service': b.service.toJson(),
                },
              )
              .toList(),
          'vehicles': account.vehicles.map((v) => v.toJson()).toList(),
          'addresses': account.addresses.map((a) => a.toJson()).toList(),
          'selectedAddressId': account.selectedAddressId,
          'preferredLocation': account.preferredLocation,
        },
      };

  static _StoredUser? fromJson(Map<String, dynamic> json) {
    final accountJson = json['account'];
    if (accountJson is! Map<String, dynamic>) return null;
    final salt = json['salt'];
    final passwordHash = json['passwordHash'];
    if (salt is! String || passwordHash is! String) return null;

    final bookingsRaw = accountJson['bookings'];
    final bookings = <WashBooking>[];
    if (bookingsRaw is List) {
      for (final b in bookingsRaw) {
        if (b is! Map<String, dynamic>) continue;
        final date = DateTime.tryParse(b['date'] as String? ?? '');
        final serviceJson = b['service'];
        if (date == null || serviceJson is! Map<String, dynamic>) continue;
        bookings.add(
          WashBooking(
            confirmationCode: b['confirmationCode'] as String? ?? '',
            date: date,
            timeSlot: b['timeSlot'] as String? ?? '',
            vehicle: b['vehicle'] as String? ?? '',
            address: b['address'] as String? ?? '',
            packagePrice: (b['packagePrice'] as num?)?.toInt() ?? 0,
            additionalCharges: (b['additionalCharges'] as num?)?.toInt() ?? 0,
            discount: (b['discount'] as num?)?.toInt() ?? 0,
            totalAmount: (b['totalAmount'] as num?)?.toInt() ?? 0,
            couponCode: b['couponCode'] as String?,
            paymentStatus: b['paymentStatus'] as String? ?? 'Pending',
            paymentMethod: b['paymentMethod'] as String?,
            paymentId: b['paymentId'] as String?,
            status: b['status'] as String? ?? 'Confirmed',
            customerId: b['customerId'] as String? ?? '',
            service: CarWashService.fromJson(serviceJson),
          ),
        );
      }
    }

    final vehiclesRaw = accountJson['vehicles'];
    final vehicles = <Vehicle>[];
    if (vehiclesRaw is List) {
      for (final v in vehiclesRaw) {
        if (v is Map<String, dynamic>) {
          final vehicle = Vehicle.fromJson(v);
          if (vehicle != null) vehicles.add(vehicle);
        } else if (v is String && v.trim().isNotEmpty) {
          // Backward compat for old string-only vehicle records.
          vehicles.add(
            Vehicle(
              id: 'legacy_${v.hashCode}',
              type: 'Car',
              brand: v.trim(),
              model: '',
              registrationNumber: 'N/A',
            ),
          );
        }
      }
    }

    final addressesRaw = accountJson['addresses'];
    final addresses = <ServiceAddress>[];
    if (addressesRaw is List) {
      for (final a in addressesRaw) {
        if (a is Map<String, dynamic>) {
          final address = ServiceAddress.fromJson(a);
          if (address != null) addresses.add(address);
        }
      }
    }

    final createdAt =
        DateTime.tryParse(accountJson['createdAt'] as String? ?? '') ??
            DateTime.now();

    return _StoredUser(
      salt: salt,
      passwordHash: passwordHash,
      account: CustomerAccount(
        id: accountJson['id'] as String? ?? '',
        name: accountJson['name'] as String? ?? '',
        email: accountJson['email'] as String? ?? '',
        phone: accountJson['phone'] as String? ?? '',
        createdAt: createdAt,
        role: accountJson['role'] as String? ?? 'customer',
        bookings: bookings,
        vehicles: vehicles,
        addresses: addresses,
        selectedAddressId: accountJson['selectedAddressId'] as String?,
        preferredLocation: accountJson['preferredLocation'] as String?,
      ),
    );
  }
}

/// Minimal FIPS 180-4 SHA-256 implementation for salted password hashing.
List<int> _sha256Bytes(List<int> input) {
  const k = <int>[
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
    0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
    0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
    0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
    0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
    0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
    0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
    0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
    0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  int rotr(int x, int n) => ((x & 0xffffffff) >> n) | ((x << (32 - n)) & 0xffffffff);

  final bitLen = input.length * 8;
  final padded = <int>[...input, 0x80];
  while ((padded.length % 64) != 56) {
    padded.add(0);
  }
  for (var shift = 56; shift >= 0; shift -= 8) {
    padded.add((bitLen >> shift) & 0xff);
  }

  var h0 = 0x6a09e667;
  var h1 = 0xbb67ae85;
  var h2 = 0x3c6ef372;
  var h3 = 0xa54ff53a;
  var h4 = 0x510e527f;
  var h5 = 0x9b05688c;
  var h6 = 0x1f83d9ab;
  var h7 = 0x5be0cd19;

  final w = List<int>.filled(64, 0);
  for (var offset = 0; offset < padded.length; offset += 64) {
    for (var i = 0; i < 16; i++) {
      final idx = offset + i * 4;
      w[i] = (padded[idx] << 24) |
          (padded[idx + 1] << 16) |
          (padded[idx + 2] << 8) |
          padded[idx + 3];
    }
    for (var i = 16; i < 64; i++) {
      final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ ((w[i - 15] & 0xffffffff) >> 3);
      final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ ((w[i - 2] & 0xffffffff) >> 10);
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
    }

    var a = h0, b = h1, c = h2, d = h3, e = h4, f = h5, g = h6, h = h7;
    for (var i = 0; i < 64; i++) {
      final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
      final ch = (e & f) ^ ((~e) & g);
      final temp1 = (h + s1 + ch + k[i] + w[i]) & 0xffffffff;
      final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final temp2 = (s0 + maj) & 0xffffffff;

      h = g;
      g = f;
      f = e;
      e = (d + temp1) & 0xffffffff;
      d = c;
      c = b;
      b = a;
      a = (temp1 + temp2) & 0xffffffff;
    }

    h0 = (h0 + a) & 0xffffffff;
    h1 = (h1 + b) & 0xffffffff;
    h2 = (h2 + c) & 0xffffffff;
    h3 = (h3 + d) & 0xffffffff;
    h4 = (h4 + e) & 0xffffffff;
    h5 = (h5 + f) & 0xffffffff;
    h6 = (h6 + g) & 0xffffffff;
    h7 = (h7 + h) & 0xffffffff;
  }

  final out = <int>[];
  for (final word in [h0, h1, h2, h3, h4, h5, h6, h7]) {
    out.add((word >> 24) & 0xff);
    out.add((word >> 16) & 0xff);
    out.add((word >> 8) & 0xff);
    out.add(word & 0xff);
  }
  return out;
}
