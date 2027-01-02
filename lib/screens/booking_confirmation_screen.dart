import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class BookingConfirmationScreen extends StatelessWidget {
  const BookingConfirmationScreen({required this.booking, super.key});

  final WashBooking booking;

  @override
  Widget build(BuildContext context) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final isPaid = booking.paymentStatus.toLowerCase().contains('paid');

    return Scaffold(
      body: AppPage(
        maxWidth: 640,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Column(
                  children: [
                    const AppIconTile(
                      icon: Icons.check_rounded,
                      size: 80,
                      iconSize: AppIconSizes.xl,
                      backgroundColor: AppColors.silverLight,
                      borderRadius: AppRadius.pill,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppBadge(
                      label: 'BOOKING CONFIRMED',
                      backgroundColor: AppColors.successLight,
                      foregroundColor: AppColors.success,
                      icon: Icons.verified_rounded,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'You’re all booked!',
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Your ShineOn doorstep wash is scheduled.',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        children: [
                          _DetailRow(label: 'Booking ID', value: booking.confirmationCode),
                          _DetailRow(label: 'Package', value: booking.service.name),
                          _DetailRow(label: 'Vehicle', value: booking.vehicle),
                          _DetailRow(label: 'Address', value: booking.address.isEmpty ? 'To be confirmed' : booking.address),
                          _DetailRow(
                            label: 'Date',
                            value: '${months[booking.date.month - 1]} ${booking.date.day}, ${booking.date.year}',
                          ),
                          _DetailRow(label: 'Time', value: booking.timeSlot),
                          _DetailRow(
                            label: 'Payment status',
                            value: booking.paymentStatus,
                            valueColor: isPaid ? AppColors.success : AppColors.deepBlue,
                          ),
                          if (booking.paymentMethod != null)
                            _DetailRow(label: 'Payment method', value: booking.paymentMethod!),
                          if (booking.paymentId != null)
                            _DetailRow(label: 'Payment ref', value: booking.paymentId!),
                          if (booking.discount > 0)
                            _DetailRow(label: 'Discount', value: '-₹${booking.discount}'),
                          _DetailRow(
                            label: 'Total paid',
                            value: '₹${booking.totalAmount > 0 ? booking.totalAmount : booking.service.price}',
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'A copy of this booking is saved to your account.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: AppButton(
                label: 'Back to home',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.isLast = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool isLast;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? AppColors.deepBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
