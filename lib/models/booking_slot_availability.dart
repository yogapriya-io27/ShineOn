class BookingSlotAvailability {
  const BookingSlotAvailability({
    required this.time,
    required this.remaining,
    required this.isPast,
  });

  final String time;
  final int remaining;
  final bool isPast;

  bool get isAvailable => !isPast && remaining > 0;
}
