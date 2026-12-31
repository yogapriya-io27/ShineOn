import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/core/theme/app_theme.dart';
import 'package:shineon_car_wash/features/services/data/service_catalog.dart';
import 'package:shineon_car_wash/features/services/domain/car_wash_service.dart';
import 'package:shineon_car_wash/features/services/presentation/widgets/service_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onBookNow,
    required this.onBookService,
    required this.onViewServices,
    super.key,
  });

  final VoidCallback onBookNow;
  final ValueChanged<CarWashService> onBookService;
  final VoidCallback onViewServices;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.blue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_car_wash_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Text('ShineOn', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              IconButton(
                onPressed: onBookNow,
                tooltip: 'Book a wash',
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'A brighter day starts here.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Your car deserves a little shine.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 22),
          _BookingBanner(onBookNow: onBookNow),
          const SizedBox(height: 24),
          const _SectionTitle(
            title: 'Made for your ride',
            subtitle: 'Pick your perfect refresh',
          ),
          const SizedBox(height: 12),
          for (final service in serviceCatalog.take(2)) ...[
            ServiceCard(service: service, onTap: () => onBookService(service)),
            const SizedBox(height: 10),
          ],
          TextButton.icon(
            onPressed: onViewServices,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Explore all services'),
            iconAlignment: IconAlignment.end,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.blue,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
          const SizedBox(height: 10),
          const _TrustRow(),
        ],
      ),
    );
  }
}

class _BookingBanner extends StatelessWidget {
  const _BookingBanner({required this.onBookNow});

  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Text(
              'YOUR CLEAN-CAR MOMENT',
              style: TextStyle(
                color: AppColors.gold,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Make time for\\na little shine.',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: Colors.white, fontSize: 26),
          ),
          const SizedBox(height: 8),
          Text(
            'Book a time that works for you. We’ll take it from here.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onBookNow,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.navy,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text('Book an appointment'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 3),
        Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _TrustRow extends StatelessWidget {
  const _TrustRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star_rounded, color: AppColors.gold),
        const SizedBox(width: 6),
        Text(
          'Loved by local drivers',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w600),
        ),
        const Spacer(),
        const Icon(Icons.verified_outlined, color: AppColors.mint, size: 19),
        const SizedBox(width: 5),
        Text('Easy booking', style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
