import 'package:shineon_car_wash/models/car_wash_service.dart';

class WashBooking {
  const WashBooking({
    required this.confirmationCode,
    required this.service,
    required this.date,
    required this.timeSlot,
    required this.vehicle,
    this.address = '',
  });

  final String confirmationCode;
  final CarWashService service;
  final DateTime date;
  final String timeSlot;
  final String vehicle;
  final String address;
}
