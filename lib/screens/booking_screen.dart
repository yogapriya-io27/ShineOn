import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/models/service_address.dart';
import 'package:shineon_car_wash/models/vehicle.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/screens/booking_confirmation_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/services/service_catalog.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';
import 'package:shineon_car_wash/widgets/service_card.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    required this.onBookingCreated,
    this.initialService,
    this.serviceBackend = defaultServiceBackend,
    this.session,
    super.key,
  });

  final ValueChanged<WashBooking> onBookingCreated;
  final CarWashService? initialService;
  final ServiceBackend serviceBackend;
  final AppSession? session;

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
  static const _manualVehicleTypes = ['Compact', 'Sedan', 'SUV / Truck'];

  List<CarWashService> _services = const [];
  CarWashService? _selectedService;
  late final List<DateTime> _dates;
  late DateTime _selectedDate;
  String _selectedTime = _timeSlots.first;
  String _manualVehicleType = _manualVehicleTypes[1];
  String? _selectedVehicleId;
  String? _selectedAddressId;
  final _manualAddressController = TextEditingController();
  bool _isLoadingServices = true;

  @override
  void initState() {
    super.initState();
    _selectedService = widget.initialService;
    final today = DateUtils.dateOnly(DateTime.now());
    _dates = List.generate(7, (index) => today.add(Duration(days: index)));
    _selectedDate = _dates.first;
    final user = widget.session?.currentUser;
    _selectedVehicleId = user?.vehicles.isNotEmpty == true ? user!.vehicles.first.id : null;
    _selectedAddressId = user?.selectedAddressId ?? (user?.addresses.isNotEmpty == true ? user!.addresses.first.id : null);
    _loadServices();
  }

  @override
  void dispose() {
    _manualAddressController.dispose();
    super.dispose();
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

  String _resolveVehicleLabel(List<Vehicle> savedVehicles) {
    if (savedVehicles.isNotEmpty) {
      final match = savedVehicles.where((v) => v.id == _selectedVehicleId);
      final v = match.isNotEmpty ? match.first : savedVehicles.first;
      final name = v.displayName.isEmpty ? v.type : v.displayName;
      return '$name (${v.registrationNumber})';
    }
    return _manualVehicleType;
  }

  String _resolveAddressLabel(List<ServiceAddress> savedAddresses) {
    if (savedAddresses.isNotEmpty) {
      final match = savedAddresses.where((a) => a.id == _selectedAddressId);
      final a = match.isNotEmpty ? match.first : savedAddresses.first;
      return a.summary;
    }
    final manual = _manualAddressController.text.trim();
    return manual.isEmpty ? 'Doorstep service address (to be confirmed)' : manual;
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.session?.currentUser;
    final savedVehicles = user?.vehicles ?? const <Vehicle>[];
    final savedAddresses = user?.addresses ?? const <ServiceAddress>[];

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
                child: Center(child: CircularProgressIndicator(color: AppColors.royalBlue)),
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
                separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final date = _dates[index];
                  return _DateOption(
                    date: date,
                    selected: DateUtils.isSameDay(date, _selectedDate),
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
                  side: BorderSide(color: selected ? AppColors.royalBlue : AppColors.border),
                  labelStyle: TextStyle(color: selected ? Colors.white : AppColors.deepBlue, fontWeight: FontWeight.w600),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.xl),
            _StepLabel(number: '4', title: 'Select your vehicle'),
            const SizedBox(height: AppSpacing.md),
            if (savedVehicles.isNotEmpty)
              ...savedVehicles.map(
                (v) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _SelectableTile(
                    selected: v.id == _selectedVehicleId,
                    title: v.displayName.isEmpty ? v.type : v.displayName,
                    subtitle: v.summary,
                    icon: Icons.directions_car_outlined,
                    onTap: () => setState(() => _selectedVehicleId = v.id),
                  ),
                ),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _manualVehicleType,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.directions_car_outlined)),
                items: _manualVehicleTypes
                    .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _manualVehicleType = v);
                },
              ),
            const SizedBox(height: AppSpacing.xl),
            _StepLabel(number: '5', title: 'Select service address'),
            const SizedBox(height: AppSpacing.md),
            if (savedAddresses.isNotEmpty)
              ...savedAddresses.map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _SelectableTile(
                    selected: a.id == _selectedAddressId,
                    title: a.line1,
                    subtitle: a.line2 + (a.locationDetails.trim().isEmpty ? '' : '\n${a.locationDetails}'),
                    icon: Icons.location_on_outlined,
                    onTap: () => setState(() => _selectedAddressId = a.id),
                  ),
                ),
              )
            else
              TextFormField(
                controller: _manualAddressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Doorstep service address',
                  hintText: 'House no, street, city, pincode',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
            const SizedBox(height: AppSpacing.xl),
            if (_selectedService != null)
              _BookingSummary(
                service: _selectedService!,
                date: _selectedDate,
                time: _selectedTime,
                vehicle: _resolveVehicleLabel(savedVehicles),
                address: _resolveAddressLabel(savedAddresses),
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
    if (service == null) {
      _showValidationError('Please select a service package.');
      return;
    }
    final user = widget.session?.currentUser;
    final savedVehicles = user?.vehicles ?? const <Vehicle>[];
    final savedAddresses = user?.addresses ?? const <ServiceAddress>[];

    if (savedVehicles.isEmpty && _manualVehicleType.trim().isEmpty) {
      _showValidationError('Please select a vehicle.');
      return;
    }
    if (savedAddresses.isEmpty && _manualAddressController.text.trim().isEmpty) {
      _showValidationError('Please enter your service address.');
      return;
    }
    if (savedAddresses.isNotEmpty && _selectedAddressId == null) {
      _showValidationError('Please select a service address.');
      return;
    }

    final booking = WashBooking(
      confirmationCode: 'SO${DateTime.now().millisecondsSinceEpoch % 1000000}',
      service: service,
      date: _selectedDate,
      timeSlot: _selectedTime,
      vehicle: _resolveVehicleLabel(savedVehicles),
      address: _resolveAddressLabel(savedAddresses),
    );
    widget.onBookingCreated(booking);
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => BookingConfirmationScreen(booking: booking),
      ),
    );
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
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
          decoration: const BoxDecoration(color: AppColors.royalBlue, shape: BoxShape.circle),
          child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
      ],
    );
  }
}

class _SelectableTile extends StatelessWidget {
  const _SelectableTile({required this.selected, required this.title, required this.subtitle, required this.icon, required this.onTap});
  final bool selected;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: selected ? AppColors.royalBlue : AppColors.border,
      color: selected ? AppColors.royalBlue.withValues(alpha: 0.04) : AppColors.surface,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: selected ? AppColors.royalBlue : AppColors.silver),
          const SizedBox(width: AppSpacing.sm),
          Icon(icon, color: AppColors.royalBlue),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateOption extends StatelessWidget {
  const _DateOption({required this.date, required this.selected, required this.onTap});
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
          border: Border.all(color: selected ? AppColors.royalBlue : AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(weekdays[date.weekday - 1], style: TextStyle(color: selected ? Colors.white70 : AppColors.muted, fontSize: 12)),
            const SizedBox(height: 4),
            Text('${date.day}', style: TextStyle(color: selected ? Colors.white : AppColors.deepBlue, fontSize: 20, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}

class _BookingSummary extends StatelessWidget {
  const _BookingSummary({required this.service, required this.date, required this.time, required this.vehicle, required this.address});
  final CarWashService service;
  final DateTime date;
  final String time;
  final String vehicle;
  final String address;
  @override
  Widget build(BuildContext context) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return AppCard(
      color: AppColors.silverMist,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Appointment summary', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          _SummaryRow(label: 'Service', value: service.name),
          _SummaryRow(label: 'Date', value: '${months[date.month - 1]} ${date.day}, ${date.year}'),
          _SummaryRow(label: 'Time', value: time),
          _SummaryRow(label: 'Vehicle', value: vehicle),
          _SummaryRow(label: 'Address', value: address),
          _SummaryRow(label: 'Total', value: '\$${service.price}', bold: true),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.bold = false});
  final String label;
  final String value;
  final bool bold;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 72, child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: bold
                  ? const TextStyle(color: AppColors.royalBlue, fontSize: 15, fontWeight: FontWeight.w800)
                  : const TextStyle(color: AppColors.deepBlue, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
