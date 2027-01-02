import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/wash_booking.dart';
import 'package:shineon_car_wash/services/app_session.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class BookingTrackingScreen extends StatefulWidget {
  const BookingTrackingScreen({
    required this.confirmationCode,
    this.session,
    this.initialBooking,
    super.key,
  });

  final AppSession? session;
  final String confirmationCode;
  final WashBooking? initialBooking;

  @override
  State<BookingTrackingScreen> createState() => _BookingTrackingScreenState();
}

class _BookingTrackingScreenState extends State<BookingTrackingScreen> {
  static const _steps = <String>[
    'Pending',
    'Confirmed',
    'Assigned',
    'In Progress',
    'Completed',
  ];

  bool _isRefreshing = false;

  WashBooking? _findBooking() {
    final session = widget.session;
    final bookings = session?.currentUser?.bookings ?? const <WashBooking>[];
    for (final b in bookings) {
      if (b.confirmationCode == widget.confirmationCode) return b;
    }
    return widget.initialBooking;
  }

  Future<void> _refresh() async {
    final session = widget.session;
    if (session == null) return;
    setState(() => _isRefreshing = true);
    try {
      await session.refreshCurrentUser();
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  int _statusIndex(String status) {
    final idx = _steps.indexOf(status);
    return idx >= 0 ? idx : 0;
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    if (session == null) return _buildScaffold(context);
    return AnimatedBuilder(
      animation: session,
      builder: (context, _) => _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final booking = _findBooking();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking tracking'),
        actions: [
          IconButton(
            onPressed: _isRefreshing ? null : _refresh,
            tooltip: 'Refresh status',
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: AppPage(
        child: booking == null
            ? const Center(child: Text('Booking not found.'))
            : ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                children: [
                  Text(
                    'Service progress',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Booking ID: ${booking.confirmationCode}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                booking.service.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            AppBadge(
                              label: booking.status.toUpperCase(),
                              backgroundColor:
                                  _statusColor(booking.status).withValues(alpha: 0.12),
                              foregroundColor: _statusColor(booking.status),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _InfoLine(label: 'Date', value: _formatDate(booking.date)),
                        _InfoLine(label: 'Time', value: booking.timeSlot),
                        _InfoLine(label: 'Vehicle', value: booking.vehicle),
                        _InfoLine(
                          label: 'Address',
                          value: booking.address.isEmpty ? 'To be confirmed' : booking.address,
                        ),
                        _InfoLine(label: 'Payment', value: booking.paymentStatus),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Status timeline', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Column(
                      children: [
                        for (var i = 0; i < _steps.length; i++)
                          _StatusStep(
                            title: _steps[i],
                            subtitle: _subtitleFor(_steps[i]),
                            isDone: i <= _statusIndex(booking.status),
                            isCurrent: i == _statusIndex(booking.status),
                            isLast: i == _steps.length - 1,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    color: AppColors.silverMist,
                    child: Row(
                      children: [
                        const Icon(Icons.sync_rounded, color: AppColors.royalBlue),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Status is synced from the ShineOn backend. Use refresh to pull the latest admin update.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  static String _subtitleFor(String status) {
    switch (status) {
      case 'Pending':
        return 'Booking received and waiting for confirmation.';
      case 'Confirmed':
        return 'Booking confirmed and scheduled.';
      case 'Assigned':
        return 'A ShineOn team member has been assigned.';
      case 'In Progress':
        return 'Your doorstep wash is in progress.';
      case 'Completed':
        return 'Service completed. Thank you for choosing ShineOn.';
      default:
        return '';
    }
  }

  static Color _statusColor(String status) {
    switch (status) {
      case 'Completed':
        return AppColors.success;
      case 'In Progress':
      case 'Assigned':
        return AppColors.royalBlue;
      case 'Confirmed':
        return AppColors.deepBlue;
      default:
        return AppColors.steel;
    }
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.deepBlue,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusStep extends StatelessWidget {
  const _StatusStep({
    required this.title,
    required this.subtitle,
    required this.isDone,
    required this.isCurrent,
    required this.isLast,
  });

  final String title;
  final String subtitle;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final color = isDone ? AppColors.royalBlue : AppColors.silver;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isDone ? AppColors.royalBlue : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: isDone ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 44,
                color: isDone ? AppColors.royalBlue : AppColors.silverLight,
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isCurrent
                            ? AppColors.royalBlue
                            : (isDone ? AppColors.deepBlue : AppColors.steel),
                      ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
