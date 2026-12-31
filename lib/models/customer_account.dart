import 'package:shineon_car_wash/models/wash_booking.dart';

/// Represents a unique registered ShineOn customer.
///
/// Every newly registered customer starts with empty personal data
/// ([bookings], [vehicles], and [preferredLocation]).
class CustomerAccount {
  const CustomerAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.createdAt,
    this.bookings = const [],
    this.vehicles = const [],
    this.preferredLocation,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final DateTime createdAt;
  final List<WashBooking> bookings;
  final List<String> vehicles;
  final String? preferredLocation;

  CustomerAccount copyWith({
    String? name,
    String? email,
    String? phone,
    List<WashBooking>? bookings,
    List<String>? vehicles,
    String? preferredLocation,
  }) {
    return CustomerAccount(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt,
      bookings: bookings ?? this.bookings,
      vehicles: vehicles ?? this.vehicles,
      preferredLocation: preferredLocation ?? this.preferredLocation,
    );
  }
}
