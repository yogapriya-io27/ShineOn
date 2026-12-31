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
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return Scaffold(
      body: AppPage(
        maxWidth: 600,
        child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Column(
              children: [
                const AppIconTile(
                  icon: Icons.check_rounded,
                  size: 88,
                  iconSize: AppIconSizes.xxl,
                  backgroundColor: AppColors.silverLight,
                  borderRadius: AppRadius.pill,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppBadge(
                  label: 'CONFIRMED · ${booking.confirmationCode}',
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
                  'We can’t wait to see you and your ride.',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                      children: [
                        _DetailRow(
                          label: 'Confirmation',
                          value: booking.confirmationCode,
                        ),
                        _DetailRow(
                          label: 'Service',
                          value: booking.service.name,
                        ),
                        _DetailRow(
                          label: 'Date',
                          value:
                              '${months[booking.date.month - 1]} ${booking.date.day}, ${booking.date.year}',
                        ),
                        _DetailRow(label: 'Time', value: booking.timeSlot),
                        _DetailRow(label: 'Vehicle', value: booking.vehicle),
                        _DetailRow(
                          label: 'Total',
                          value: '\$${booking.service.price}',
                          isLast: true,
                        ),
                      ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Back to home',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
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
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.deepBlue,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
