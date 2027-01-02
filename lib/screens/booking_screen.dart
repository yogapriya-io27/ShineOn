import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/booking_slot_availability.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/models/payment.dart';
import 'package:shineon_car_wash/models/pricing_breakdown.dart';
import 'package:shineon_car_wash/models/service_address.dart';
import 'package:shineon_car_wash/models/vehicle.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/screens/booking_confirmation_screen.dart';
import 'package:shineon_car_wash/screens/payment_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/services/auth_service.dart';
import 'package:shineon_car_wash/services/service_catalog.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';
import 'package:shineon_car_wash/widgets/service_card.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    required this.onBookingCreated,
    this.initialService,
    this.serviceBackend,
    this.session,
    super.key,
  });

  final ValueChanged<WashBooking> onBookingCreated;
  final CarWashService? initialService;
  final ServiceBackend? serviceBackend;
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
  String? _selectedTime;
  String _manualVehicleType = _manualVehicleTypes[1];
  String? _selectedVehicleId;
  String? _selectedAddressId;
  final _manualAddressController = TextEditingController();
  final _couponController = TextEditingController();
  bool _isLoadingServices = true;
  bool _isLoadingAvailability = true;
  bool _isSubmitting = false;
  bool _isQuotingPrice = false;
  String? _couponError;
  String? _appliedCouponCode;
  PricingBreakdown? _pricing;
  List<BookingSlotAvailability> _availability = const [];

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
    _loadAvailability();
  }

  @override
  void dispose() {
    _manualAddressController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _loadServices() async {
    try {
      final services = await (widget.serviceBackend ?? defaultServiceBackend).fetchServices();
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
      await _refreshQuote();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _services = const [];
        _isLoadingServices = false;
      });
    }
  }

  Future<void> _refreshQuote({String? couponCode}) async {
    final service = _selectedService;
    if (service == null) return;
    setState(() {
      _isQuotingPrice = true;
      _couponError = null;
    });
    try {
      final rawCode = couponCode ?? _appliedCouponCode;
      final normalized = rawCode?.trim();
      final quote = await _quotePrice(
        service: service,
        couponCode: (normalized == null || normalized.isEmpty) ? null : normalized,
      );
      if (!mounted) return;
      setState(() {
        _pricing = quote;
        _appliedCouponCode = quote.couponCode;
        _couponError = null;
        _isQuotingPrice = false;
      });
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _couponError = e.message;
        _isQuotingPrice = false;
        _appliedCouponCode = couponCode == null ? _appliedCouponCode : null;
      });
      // Keep a valid base quote without coupon if coupon failed.
      if (couponCode != null) {
        try {
          final base = await _quotePrice(service: service);
          if (!mounted) return;
          setState(() => _pricing = base);
        } catch (_) {}
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isQuotingPrice = false);
    }
  }

  Future<PricingBreakdown> _quotePrice({required CarWashService service, String? couponCode}) {
    final session = widget.session;
    if (session != null) {
      return session.quotePrice(service: service, couponCode: couponCode);
    }
    // Guest fallback: local transparent calculation (same rules).
    final packagePrice = service.price;
    const additionalCharges = 149;
    var discount = 0;
    final normalized = couponCode?.trim().toUpperCase();
    String? description;
    String? applied;
    if (normalized != null && normalized.isNotEmpty) {
      if (normalized == 'SHINE10') {
        discount = ((packagePrice * 10) / 100).round();
        description = '10% off your wash';
        applied = normalized;
      } else if (normalized == 'FIRSTWASH') {
        discount = 100;
        description = '₹100 off your first wash';
        applied = normalized;
      } else if (normalized == 'EXPIRED20') {
        throw const AuthException(AuthErrorCode.invalidInput, 'This coupon has expired.');
      } else {
        throw const AuthException(AuthErrorCode.invalidInput, 'Invalid coupon code. Please check and try again.');
      }
    }
    final total = packagePrice + additionalCharges - discount;
    return Future.value(PricingBreakdown(
      packagePrice: packagePrice,
      additionalCharges: additionalCharges,
      discount: discount > packagePrice + additionalCharges ? packagePrice + additionalCharges : discount,
      total: total < 0 ? 0 : total,
      couponCode: applied,
      couponDescription: description,
    ));
  }

  Future<void> _loadAvailability() async {
    setState(() => _isLoadingAvailability = true);
    try {
      final session = widget.session;
      var date = _selectedDate;
      var availability = session != null
          ? await session.getAvailability(date: date, slots: _timeSlots)
          : _fallbackAvailability(date);

      // If no slots remain today, move to the next available day automatically.
      if (!availability.any((s) => s.isAvailable)) {
        for (final candidate in _dates) {
          if (candidate.isBefore(DateUtils.dateOnly(date))) continue;
          final candidateAvailability = session != null
              ? await session.getAvailability(date: candidate, slots: _timeSlots)
              : _fallbackAvailability(candidate);
          if (candidateAvailability.any((s) => s.isAvailable)) {
            date = candidate;
            availability = candidateAvailability;
            break;
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _selectedDate = date;
        _availability = availability;
        _isLoadingAvailability = false;
        final current = _selectedTime;
        final currentIsAvailable =
            availability.any((s) => s.time == current && s.isAvailable);
        if (!currentIsAvailable) {
          final firstAvailable = availability.where((s) => s.isAvailable).toList();
          _selectedTime =
              firstAvailable.isNotEmpty ? firstAvailable.first.time : null;
        }
      });
    } catch (_) {
      if (!mounted) return;
      final availability = _fallbackAvailability(_selectedDate);
      setState(() {
        _availability = availability;
        _isLoadingAvailability = false;
        final firstAvailable = availability.where((s) => s.isAvailable).toList();
        _selectedTime ??=
            firstAvailable.isNotEmpty ? firstAvailable.first.time : null;
      });
    }
  }

  List<BookingSlotAvailability> _fallbackAvailability(DateTime date) {
    final now = DateTime.now();
    return _timeSlots.map((time) {
      // Simple past check fallback.
      final slot = _parseSlot(date, time);
      final isPast = slot != null && slot.isBefore(now);
      return BookingSlotAvailability(time: time, remaining: isPast ? 0 : 2, isPast: isPast);
    }).toList();
  }

  DateTime? _parseSlot(DateTime date, String time) {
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
                      onTap: () {
                        setState(() => _selectedService = service);
                        _refreshQuote();
                      },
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
                    onTap: () {
                      setState(() => _selectedDate = date);
                      _loadAvailability();
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _StepLabel(number: '3', title: 'Choose a time'),
            const SizedBox(height: AppSpacing.md),
            if (_isLoadingAvailability)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.royalBlue),
                  ),
                ),
              )
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: _availability.map((slot) {
                  final selected = slot.time == _selectedTime;
                  final unavailable = !slot.isAvailable;
                  final label = slot.isPast
                      ? '${slot.time} • Past'
                      : slot.remaining <= 0
                          ? '${slot.time} • Full'
                          : '${slot.time} • ${slot.remaining} left';
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: unavailable ? null : (_) => setState(() => _selectedTime = slot.time),
                    showCheckmark: false,
                    selectedColor: AppColors.royalBlue,
                    disabledColor: AppColors.silverLight,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: selected
                          ? AppColors.royalBlue
                          : unavailable
                              ? AppColors.border
                              : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: selected
                          ? Colors.white
                          : unavailable
                              ? AppColors.steel
                              : AppColors.deepBlue,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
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
            _StepLabel(number: '6', title: 'Pricing & coupon'),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Apply coupon', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _couponController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'Enter coupon code',
                            prefixIcon: Icon(Icons.local_offer_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      AppButton(
                        label: 'Apply',
                        expanded: false,
                        onPressed: _isQuotingPrice
                            ? null
                            : () => _refreshQuote(
                                  couponCode: _couponController.text.trim(),
                                ),
                      ),
                    ],
                  ),
                  if (_couponError != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _couponError!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                  if (_appliedCouponCode != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Coupon $_appliedCouponCode applied (${_pricing?.couponDescription ?? ''})',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _couponController.clear();
                            setState(() {
                              _appliedCouponCode = null;
                              _couponError = null;
                            });
                            _refreshQuote(couponCode: '');
                          },
                          child: const Text('Remove'),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_pricing != null)
              _PricingSummaryCard(pricing: _pricing!, isLoading: _isQuotingPrice),
            const SizedBox(height: AppSpacing.xl),
            if (_selectedService != null)
              _BookingSummary(
                service: _selectedService!,
                date: _selectedDate,
                time: _selectedTime ?? 'Select a time slot',
                vehicle: _resolveVehicleLabel(savedVehicles),
                address: _resolveAddressLabel(savedAddresses),
                total: _pricing?.total,
              ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: _isSubmitting
                  ? 'Processing…'
                  : (widget.session?.isAuthenticated == true
                      ? 'Proceed to payment'
                      : 'Confirm appointment'),
              onPressed: (_selectedService == null || _selectedTime == null || _isSubmitting)
                  ? null
                  : _confirmBooking,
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

  Future<void> _confirmBooking() async {
    final service = _selectedService;
    if (service == null) {
      _showValidationError('Please select a service package.');
      return;
    }
    final selectedTime = _selectedTime;
    if (selectedTime == null || selectedTime.isEmpty) {
      _showValidationError('Please select an available time slot.');
      return;
    }
    final selectedSlot = _availability.where((s) => s.time == selectedTime).toList();
    if (selectedSlot.isNotEmpty && !selectedSlot.first.isAvailable) {
      _showValidationError('That time slot is no longer available. Please choose another.');
      _loadAvailability();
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

    final PricingBreakdown pricing;
    try {
      pricing = _pricing ?? await _quotePrice(service: service, couponCode: _appliedCouponCode);
    } on AuthException catch (e) {
      _showValidationError(e.message);
      return;
    }
    if (!mounted) return;

    final confirmationCode =
        'SO${DateTime.now().millisecondsSinceEpoch % 1000000}';

    setState(() => _isSubmitting = true);
    try {
      PaymentOrder? paid;
      if (widget.session?.isAuthenticated == true) {
        paid = await Navigator.of(context).push<PaymentOrder>(
          MaterialPageRoute<PaymentOrder>(
            builder: (_) => PaymentScreen(
              session: widget.session!,
              pricing: pricing,
              description: 'ShineOn ${service.name} booking',
            ),
          ),
        );
        if (!mounted) return;
        if (paid == null || paid.status != PaymentStatus.success) {
          setState(() => _isSubmitting = false);
          _showValidationError('Payment not completed. Your booking was not confirmed.');
          return;
        }
      }

      final booking = WashBooking(
        confirmationCode: confirmationCode,
        service: service,
        date: _selectedDate,
        timeSlot: selectedTime,
        vehicle: _resolveVehicleLabel(savedVehicles),
        address: _resolveAddressLabel(savedAddresses),
        customerId: widget.session?.currentUser?.id ?? '',
        packagePrice: pricing.packagePrice,
        additionalCharges: pricing.additionalCharges,
        discount: pricing.discount,
        totalAmount: pricing.total,
        couponCode: pricing.couponCode,
        paymentStatus: paid?.status == PaymentStatus.success ? 'Paid (Verified)' : 'Pay at service',
        paymentMethod: paid == null ? null : _paymentMethodLabel(paid),
        paymentId: paid?.orderId,
        status: 'Confirmed',
      );

      if (widget.session?.isAuthenticated == true) {
        await widget.session!.addBooking(booking);
      } else {
        widget.onBookingCreated(booking);
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement<void, void>(
        MaterialPageRoute<void>(
          builder: (_) => BookingConfirmationScreen(booking: booking),
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showValidationError(e.message);
      _loadAvailability();
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showValidationError('Unable to confirm booking. Please try again.');
      return;
    }
  }

  String _paymentMethodLabel(PaymentOrder order) {
    // Payment method is recorded at verification time; show INR gateway label.
    return 'Online payment (INR)';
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
  const _BookingSummary({required this.service, required this.date, required this.time, required this.vehicle, required this.address, this.total});
  final CarWashService service;
  final DateTime date;
  final String time;
  final String vehicle;
  final String address;
  final int? total;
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
          _SummaryRow(label: 'Total', value: '₹${total ?? service.price}', bold: true),
        ],
      ),
    );
  }
}

class _PricingSummaryCard extends StatelessWidget {
  const _PricingSummaryCard({required this.pricing, required this.isLoading});
  final PricingBreakdown pricing;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Pricing summary', style: Theme.of(context).textTheme.titleMedium)),
              if (isLoading)
                const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          _SummaryRow(label: 'Package', value: '₹${pricing.packagePrice}'),
          _SummaryRow(label: 'Service fee', value: '₹${pricing.additionalCharges}'),
          _SummaryRow(
            label: 'Discount',
            value: pricing.discount > 0 ? '-₹${pricing.discount}' : '₹0',
          ),
          const Divider(height: AppSpacing.lg),
          _SummaryRow(label: 'Final payable', value: '₹${pricing.total}', bold: true),
          if (pricing.couponCode != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Coupon ${pricing.couponCode} applied. Final amount is verified on booking.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.success),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'Final amount is verified on booking.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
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
