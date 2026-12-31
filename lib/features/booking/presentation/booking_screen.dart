import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/core/theme/app_theme.dart';
import 'package:shineon_car_wash/features/booking/domain/wash_booking.dart';
import 'package:shineon_car_wash/features/booking/presentation/booking_confirmation_screen.dart';
import 'package:shineon_car_wash/features/services/data/service_catalog.dart';
import 'package:shineon_car_wash/features/services/domain/car_wash_service.dart';
import 'package:shineon_car_wash/features/services/presentation/widgets/service_card.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    required this.onBookingCreated,
    this.initialService,
    super.key,
  });

  final ValueChanged<WashBooking> onBookingCreated;
  final CarWashService? initialService;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const _timeSlots = [
    '9:00 AM',
    '10:30 AM',
    '12:00 PM',
    '1:30 PM',
    '3:00 PM',
    '4:30 PM',
  ];
  static const _vehicles = ['Compact', 'Sedan', 'SUV / Truck'];

  late CarWashService _selectedService;
  late final List<DateTime> _dates;
  late DateTime _selectedDate;
  String _selectedTime = _timeSlots.first;
  String _selectedVehicle = _vehicles[1];

  @override
  void initState() {
    super.initState();
    _selectedService = widget.initialService ?? serviceCatalog.first;
    final today = DateUtils.dateOnly(DateTime.now());
    _dates = List.generate(7, (index) => today.add(Duration(days: index)));
    _selectedDate = _dates.first;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book your wash')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _StepLabel(number: '1', title: 'Choose your wash'),
            const SizedBox(height: 12),
            for (final service in serviceCatalog) ...[
              ServiceCard(
                service: service,
                selected: service.id == _selectedService.id,
                onTap: () => setState(() => _selectedService = service),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 14),
            _StepLabel(number: '2', title: 'Pick a day'),
            const SizedBox(height: 12),
            SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _dates.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final date = _dates[index];
                  final selected = DateUtils.isSameDay(date, _selectedDate);
                  return _DateOption(
                    date: date,
                    selected: selected,
                    onTap: () => setState(() => _selectedDate = date),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            _StepLabel(number: '3', title: 'Choose a time'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 9,
              runSpacing: 9,
              children: _timeSlots.map((time) {
                final selected = time == _selectedTime;
                return ChoiceChip(
                  label: Text(time),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedTime = time),
                  showCheckmark: false,
                  selectedColor: AppColors.blue,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: selected ? AppColors.blue : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 7,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            _StepLabel(number: '4', title: 'Select your vehicle'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedVehicle,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                prefixIcon: const Icon(Icons.directions_car_outlined),
              ),
              items: _vehicles
                  .map(
                    (vehicle) =>
                        DropdownMenuItem(value: vehicle, child: Text(vehicle)),
                  )
                  .toList(),
              onChanged: (vehicle) {
                if (vehicle != null) {
                  setState(() => _selectedVehicle = vehicle);
                }
              },
            ),
            const SizedBox(height: 20),
            _BookingSummary(
              service: _selectedService,
              date: _selectedDate,
              time: _selectedTime,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _confirmBooking,
              child: const Text('Confirm appointment'),
            ),
            const SizedBox(height: 10),
            const Text(
              'Payment is handled at the wash location.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmBooking() {
    final booking = WashBooking(
      confirmationCode: 'SO${DateTime.now().millisecondsSinceEpoch % 1000000}',
      service: _selectedService,
      date: _selectedDate,
      timeSlot: _selectedTime,
      vehicle: _selectedVehicle,
    );
    widget.onBookingCreated(booking);
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => BookingConfirmationScreen(booking: booking),
      ),
    );
  }
}

class _StepLabel extends StatelessWidget {
  const _StepLabel({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.blue,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _DateOption extends StatelessWidget {
  const _DateOption({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: 60,
        decoration: BoxDecoration(
          color: selected ? AppColors.blue : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? AppColors.blue : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekdays[date.weekday - 1],
              style: TextStyle(
                color: selected ? Colors.white : AppColors.muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${date.day}',
              style: TextStyle(
                color: selected ? Colors.white : AppColors.navy,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingSummary extends StatelessWidget {
  const _BookingSummary({
    required this.service,
    required this.date,
    required this.time,
  });

  final CarWashService service;
  final DateTime date;
  final String time;

  @override
  Widget build(BuildContext context) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_long_outlined, color: AppColors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${service.name} · ${months[date.month - 1]} ${date.day} · $time',
              style: const TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '\$${service.price}',
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
