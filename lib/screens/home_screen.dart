import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/services/service_catalog.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';
import 'package:shineon_car_wash/widgets/service_card.dart';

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
    return AppPage(
      maxWidth: 920,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
        children: [
          Row(
            children: [
              const AppIconTile(
                icon: Icons.local_car_wash_rounded,
                backgroundColor: AppColors.royalBlue,
                foregroundColor: Colors.white,
                size: 44,
                borderRadius: AppRadius.control,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                'ShineOn',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onBookNow,
                tooltip: 'Book a wash',
                icon: const Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          Text(
            'A brighter day starts here.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Your car deserves a little shine.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _BookingBanner(onBookNow: onBookNow),
          const SizedBox(height: AppSpacing.section),
          const AppSectionHeader(
            title: 'Made for your ride',
            subtitle: 'Pick your perfect refresh',
          ),
          const SizedBox(height: AppSpacing.md),
          AppResponsiveGrid(
            children: [
              for (final service in serviceCatalog.take(2))
                ServiceCard(
                  service: service,
                  onTap: () => onBookService(service),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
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
          const SizedBox(height: AppSpacing.md),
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
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        gradient: AppGradients.royalHero,
        borderRadius: BorderRadius.circular(AppRadius.panel),
        boxShadow: AppShadows.hero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppBadge(
            label: 'YOUR CLEAN-CAR MOMENT',
            backgroundColor: AppColors.silver.withValues(alpha: 0.2),
            foregroundColor: AppColors.silverLight,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Make time for\na little shine.',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: Colors.white, fontSize: 26),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Book a time that works for you. We’ll take it from here.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.82),
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Book an appointment',
            icon: Icons.calendar_month_rounded,
            onPressed: onBookNow,
          ),
        ],
      ),
    );
  }
}

class _TrustRow extends StatelessWidget {
  const _TrustRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star_rounded, color: AppColors.royalBlue),
        const SizedBox(width: AppSpacing.sm),
        Text(
          'Loved by local drivers',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w600),
        ),
        const Spacer(),
        const Icon(
          Icons.verified_outlined,
          color: AppColors.steel,
          size: 19,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text('Easy booking', style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
