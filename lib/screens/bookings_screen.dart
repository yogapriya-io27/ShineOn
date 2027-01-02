import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/screens/booking_tracking_screen.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({
    required this.bookings,
    required this.onBookNow,
    this.session,
    super.key,
  });

  final List<WashBooking> bookings;
  final VoidCallback onBookNow;
  final AppSession? session;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your appointments',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'All your ShineOn visits, together.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.xxl),
            Expanded(
              child: bookings.isEmpty
                  ? _EmptyBookings(onBookNow: onBookNow)
                  : ListView.separated(
                      itemCount: bookings.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) => _BookingCard(
                        booking: bookings[index],
                        onTap: () {
                          Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => BookingTrackingScreen(
                                session: session,
                                confirmationCode: bookings[index].confirmationCode,
                                initialBooking: bookings[index],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyBookings extends StatelessWidget {
  const _EmptyBookings({required this.onBookNow});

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
          Text(
            'Nothing on the calendar yet',
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Book your first wash and we’ll save the details here.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Book a wash',
            onPressed: onBookNow,
            variant: AppButtonVariant.secondary,
            expanded: false,
          ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, this.onTap});

  final WashBooking booking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
      onTap: onTap,
      child: Row(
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
                Text(
                  weekdays[booking.date.weekday - 1],
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '${booking.date.day}',
                  style: const TextStyle(
                    color: AppColors.deepBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.service.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${months[booking.date.month - 1]} ${booking.date.day} · ${booking.timeSlot}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${booking.vehicle} · ₹${booking.totalAmount > 0 ? booking.totalAmount : booking.service.price}',
                  style: const TextStyle(
                    color: AppColors.royalBlue,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Status: ${booking.status}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.deepBlue,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.silver),
        ],
      ),
    );
  }
}
