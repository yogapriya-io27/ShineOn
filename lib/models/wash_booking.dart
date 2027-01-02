import 'package:shineon_car_wash/models/car_wash_service.dart';

class WashBooking {
  const WashBooking({
    required this.confirmationCode,
    required this.service,
    required this.date,
    required this.timeSlot,
    required this.vehicle,
    this.address = '',
    this.packagePrice = 0,
    this.additionalCharges = 0,
    this.discount = 0,
    this.totalAmount = 0,
    this.couponCode,
    this.paymentStatus = 'Pending',
    this.paymentMethod,
    this.paymentId,
  });

  final String confirmationCode;
  final CarWashService service;
  final DateTime date;
  final String timeSlot;
  final String vehicle;
  final String address;
  final int packagePrice;
  final int additionalCharges;
  final int discount;
  final int totalAmount;
  final String? couponCode;
  final String paymentStatus;
  final String? paymentMethod;
  final String? paymentId;
}
