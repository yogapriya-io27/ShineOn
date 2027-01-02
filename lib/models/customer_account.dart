import 'package:shineon_car_wash/models/service_address.dart';
import 'package:shineon_car_wash/models/vehicle.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';

/// Represents a unique registered ShineOn customer.
///
/// Every newly registered customer starts with empty personal data
/// ([bookings], [vehicles], [addresses], and no selected address/location).
class CustomerAccount {
  const CustomerAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.createdAt,
    this.role = 'customer',
    this.bookings = const [],
    this.vehicles = const [],
    this.addresses = const [],
    this.selectedAddressId,
    this.preferredLocation,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final DateTime createdAt;
  final String role; // 'customer' | 'admin'
  final List<WashBooking> bookings;
  final List<Vehicle> vehicles;
  final List<ServiceAddress> addresses;
  final String? selectedAddressId;
  final String? preferredLocation;

  bool get isAdmin => role == 'admin';

  ServiceAddress? get selectedAddress {
    for (final address in addresses) {
      if (address.id == selectedAddressId) return address;
    }
    return null;
  }

  CustomerAccount copyWith({
    String? name,
    String? email,
    String? phone,
    List<WashBooking>? bookings,
    List<Vehicle>? vehicles,
    List<ServiceAddress>? addresses,
    Object? selectedAddressId = _sentinel,
    Object? preferredLocation = _sentinel,
  }) {
    return CustomerAccount(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt,
      role: role,
      bookings: bookings ?? this.bookings,
      vehicles: vehicles ?? this.vehicles,
      addresses: addresses ?? this.addresses,
      selectedAddressId: identical(selectedAddressId, _sentinel)
          ? this.selectedAddressId
          : selectedAddressId as String?,
      preferredLocation: identical(preferredLocation, _sentinel)
          ? this.preferredLocation
          : preferredLocation as String?,
    );
  }

  static const Object _sentinel = Object();
}
