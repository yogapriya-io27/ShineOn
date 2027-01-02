import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/screens/booking_tracking_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({
    required this.bookings,
    required this.onBookNow,
    this.onRebook,
    this.session,
    super.key,
  });

  final List<WashBooking> bookings;
  final VoidCallback onBookNow;
  final ValueChanged<CarWashService>? onRebook;
  final AppSession? session;

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcoming = widget.bookings.where((b) => _isUpcoming(b, now)).toList();
    final completed = widget.bookings.where((b) => b.status == 'Completed').toList();
    final cancelled = widget.bookings.where((b) => b.status == 'Cancelled').toList();

    return DefaultTabController(
      length: 3,
      child: AppPage(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your bookings', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.session?.isAuthenticated == true
                    ? 'Track and manage your ShineOn bookings.'
                    : 'Your ShineOn visits, together.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.lg),
              const TabBar(
                tabs: [
                  Tab(text: 'Upcoming'),
                  Tab(text: 'Completed'),
                  Tab(text: 'Cancelled'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: TabBarView(
                  children: [
                    _BookingList(
                      bookings: upcoming,
                      emptyTitle: 'No upcoming bookings',
                      emptySubtitle: 'Book your next wash and we’ll save it here.',
                      onBookNow: widget.onBookNow,
                      session: widget.session,
                      onRebook: widget.onRebook,
                    ),
                    _BookingList(
                      bookings: completed,
                      emptyTitle: 'No completed bookings yet',
                      emptySubtitle: 'Completed services will appear here.',
                      onBookNow: widget.onBookNow,
                      session: widget.session,
                      onRebook: widget.onRebook,
                    ),
                    _BookingList(
                      bookings: cancelled,
                      emptyTitle: 'No cancelled bookings',
                      emptySubtitle: 'Cancelled bookings will appear here.',
                      onBookNow: widget.onBookNow,
                      session: widget.session,
                      onRebook: widget.onRebook,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isUpcoming(WashBooking b, DateTime now) {
    return b.status != 'Completed' && b.status != 'Cancelled';
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({
    required this.bookings,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onBookNow,
    required this.session,
    required this.onRebook,
  });

  final List<WashBooking> bookings;
  final String emptyTitle;
  final String emptySubtitle;
  final VoidCallback onBookNow;
  final AppSession? session;
  final ValueChanged<CarWashService>? onRebook;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return _EmptyBookings(title: emptyTitle, subtitle: emptySubtitle, onBookNow: onBookNow);
    }
    return ListView.separated(
      itemCount: bookings.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) => _BookingCard(
        booking: bookings[index],
        session: session,
        onRebook: onRebook,
      ),
    );
  }
}

class _EmptyBookings extends StatelessWidget {
  const _EmptyBookings({required this.title, required this.subtitle, required this.onBookNow});

  final String title;
  final String subtitle;
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIconTile(
            icon: Icons.calendar_month_outlined,
            size: 76,
            iconSize: AppIconSizes.xl,
            backgroundColor: AppColors.silverLight,
            borderRadius: AppRadius.pill,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle, style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          AppButton(label: 'Book a wash', onPressed: onBookNow, variant: AppButtonVariant.secondary, expanded: false),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.session, required this.onRebook});

  final WashBooking booking;
  final AppSession? session;
  final ValueChanged<CarWashService>? onRebook;

  @override
  Widget build(BuildContext context) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final canRebook = onRebook != null && (booking.status == 'Completed' || booking.status == 'Cancelled');

    return AppCard(
      onTap: () {
        Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => BookingTrackingScreen(
              session: session,
              confirmationCode: booking.confirmationCode,
              initialBooking: booking,
            ),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.silverLight,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(weekdays[booking.date.weekday - 1], style: Theme.of(context).textTheme.bodySmall),
                    Text('${booking.date.day}', style: const TextStyle(color: AppColors.deepBlue, fontSize: 20, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.service.name, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text('${months[booking.date.month - 1]} ${booking.date.day} · ${booking.timeSlot}', style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text('Booking ID: ${booking.confirmationCode}', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              AppBadge(
                label: booking.status.toUpperCase(),
                backgroundColor: _statusColor(booking.status).withValues(alpha: 0.12),
                foregroundColor: _statusColor(booking.status),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _DetailLine(label: 'Vehicle', value: booking.vehicle),
          _DetailLine(label: 'Address', value: booking.address.isEmpty ? 'To be confirmed' : booking.address),
          _DetailLine(label: 'Payment', value: '${booking.paymentStatus} • ₹${booking.totalAmount > 0 ? booking.totalAmount : booking.service.price}'),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => BookingTrackingScreen(
                        session: session,
                        confirmationCode: booking.confirmationCode,
                        initialBooking: booking,
                      ),
                    ),
                  );
                },
                child: const Text('View details'),
              ),
              if (canRebook) ...[
                const SizedBox(width: AppSpacing.sm),
                TextButton(
                  onPressed: () => onRebook!(booking.service),
                  child: const Text('Rebook'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  static Color _statusColor(String status) {
    switch (status) {
      case 'Completed':
        return AppColors.success;
      case 'Cancelled':
        return AppColors.error;
      case 'In Progress':
      case 'Assigned':
        return AppColors.royalBlue;
      case 'Confirmed':
        return AppColors.deepBlue;
      default:
        return AppColors.steel;
    }
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 62, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.deepBlue))),
        ],
      ),
    );
  }
}
