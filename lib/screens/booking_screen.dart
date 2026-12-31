import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/screens/booking_confirmation_screen.dart';
import 'package:shineon_car_wash/services/service_catalog.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';
import 'package:shineon_car_wash/widgets/service_card.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    required this.onBookingCreated,
    this.initialService,
    this.serviceBackend = defaultServiceBackend,
    super.key,
  });

  final ValueChanged<WashBooking> onBookingCreated;
  final CarWashService? initialService;
  final ServiceBackend serviceBackend;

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

  List<CarWashService> _services = const [];
  CarWashService? _selectedService;
  late final List<DateTime> _dates;
  late DateTime _selectedDate;
  String _selectedTime = _timeSlots.first;
  String _selectedVehicle = _vehicles[1];
  bool _isLoadingServices = true;

  @override
  void initState() {
    super.initState();
    _selectedService = widget.initialService;
    final today = DateUtils.dateOnly(DateTime.now());
    _dates = List.generate(7, (index) => today.add(Duration(days: index)));
    _selectedDate = _dates.first;
    _loadServices();
  }

  Future<void> _loadServices() async {
    try {
      final services = await widget.serviceBackend.fetchServices();
      if (!mounted) return;
      setState(() {
        _services = services;
        final initial = _selectedService;
        if (initial != null) {
          final match = services.where((s) => s.id == initial.id);
          _selectedService = match.isNotEmpty ? match.first : initial;
        } else {
          _selectedService = services.isNotEmpty ? services.first : null;
        }
        _isLoadingServices = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _services = const [];
        _isLoadingServices = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book your wash')),
      body: AppPage(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          children: [
            _StepLabel(number: '1', title: 'Choose your wash'),
            const SizedBox(height: AppSpacing.md),
            if (_isLoadingServices && _services.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.royalBlue),
                ),
              )
            else
              AppResponsiveGrid(
                children: [
                  for (final service in _services)
                    ServiceCard(
                      service: service,
                      selected: service.id == _selectedService?.id,
                      onTap: () => setState(() => _selectedService = service),
                    ),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            _StepLabel(number: '2', title: 'Pick a day'),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _dates.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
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
            const SizedBox(height: AppSpacing.xl),
            _StepLabel(number: '3', title: 'Choose a time'),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: _timeSlots.map((time) {
                final selected = time == _selectedTime;
                return ChoiceChip(
                  label: Text(time),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedTime = time),
                  showCheckmark: false,
                  selectedColor: AppColors.royalBlue,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected ? AppColors.royalBlue : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.deepBlue,
                    fontWeight: FontWeight.w600,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 7,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            _StepLabel(number: '4', title: 'Select your vehicle'),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _selectedVehicle,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.directions_car_outlined),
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
            const SizedBox(height: AppSpacing.xl),
            if (_selectedService != null)
              _BookingSummary(
                service: _selectedService!,
                date: _selectedDate,
                time: _selectedTime,
              ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Confirm appointment',
              onPressed: _selectedService == null ? null : _confirmBooking,
            ),
            const SizedBox(height: AppSpacing.sm),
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
    final service = _selectedService;
    if (service == null) return;
    final booking = WashBooking(
      confirmationCode: 'SO${DateTime.now().millisecondsSinceEpoch % 1000000}',
      service: service,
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
            color: AppColors.royalBlue,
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
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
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
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: Container(
        width: 60,
        decoration: BoxDecoration(
          color: selected ? AppColors.royalBlue : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(
            color: selected ? AppColors.royalBlue : AppColors.border,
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
    return AppCard(
      color: AppColors.silverLight,
      borderColor: AppColors.silver,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          const Icon(Icons.receipt_long_outlined, color: AppColors.royalBlue),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              '${service.name} · ${months[date.month - 1]} ${date.day} · $time',
              style: const TextStyle(
                color: AppColors.deepBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            '\$${service.price}',
            style: const TextStyle(
              color: AppColors.deepBlue,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
