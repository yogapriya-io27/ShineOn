import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';
import 'package:shineon_car_wash/widgets/service_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.onBookNow,
    required this.onBookService,
    required this.onViewServices,
    required this.onViewBookings,
    this.userName,
    this.services = const [],
    this.isLoadingServices = false,
    super.key,
  });

  final VoidCallback onBookNow;
  final ValueChanged<CarWashService> onBookService;
  final VoidCallback onViewServices;
  final VoidCallback onViewBookings;
  final String? userName;
  final List<CarWashService> services;
  final bool isLoadingServices;

  @override
  Widget build(BuildContext context) {
    final greetingName = (userName != null && userName!.trim().isNotEmpty)
        ? userName!.trim().split(' ').first
        : null;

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ShineOn',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      greetingName != null
                          ? 'Welcome back, $greetingName'
                          : 'Welcome to ShineOn',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.steel,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onViewBookings,
                tooltip: 'Your appointments',
                icon: const Icon(Icons.calendar_month_outlined),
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
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _BookingBanner(onBookNow: onBookNow),
          const SizedBox(height: AppSpacing.section),
          AppSectionHeader(
            title: 'Quick actions',
            subtitle: 'Everything you need, one tap away',
          ),
          const SizedBox(height: AppSpacing.md),
          _QuickActions(
            onBookNow: onBookNow,
            onViewServices: onViewServices,
            onViewBookings: onViewBookings,
          ),
          const SizedBox(height: AppSpacing.section),
          const AppSectionHeader(
            title: 'Service categories',
            subtitle: 'Choose the care your car needs',
          ),
          const SizedBox(height: AppSpacing.md),
          _CategoryGrid(onCategoryTap: onViewServices),
          const SizedBox(height: AppSpacing.section),
          const AppSectionHeader(
            title: 'Popular packages',
            subtitle: 'Pick your perfect refresh',
          ),
          const SizedBox(height: AppSpacing.md),
          if (isLoadingServices && services.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.royalBlue),
              ),
            )
          else
            AppResponsiveGrid(
              children: [
                for (final service in services.take(2))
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
          const SizedBox(height: AppSpacing.lg),
          const AppSectionHeader(
            title: 'Special offer',
            subtitle: 'A little extra shine for you',
          ),
          const SizedBox(height: AppSpacing.md),
          _OfferCard(onBookNow: onBookNow),
          const SizedBox(height: AppSpacing.xxl),
          const _TrustRow(),
          const SizedBox(height: AppSpacing.md),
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
            style: Theme.of(context)
                .textTheme
                .headlineMedium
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

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onBookNow,
    required this.onViewServices,
    required this.onViewBookings,
  });

  final VoidCallback onBookNow;
  final VoidCallback onViewServices;
  final VoidCallback onViewBookings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.calendar_month_rounded,
            label: 'Book a wash',
            onTap: onBookNow,
            highlighted: true,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.local_car_wash_outlined,
            label: 'Services',
            onTap: onViewServices,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.receipt_long_outlined,
            label: 'My bookings',
            onTap: onViewBookings,
          ),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? AppColors.royalBlue : AppColors.deepBlue;
    final bg = highlighted ? AppColors.royalBlue.withValues(alpha: 0.08) : AppColors.surface;
    final border = highlighted
        ? AppColors.royalBlue.withValues(alpha: 0.25)
        : AppColors.border;

    return AppCard(
      onTap: onTap,
      color: bg,
      borderColor: border,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: fg, size: AppIconSizes.lg),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.onCategoryTap});

  final VoidCallback onCategoryTap;

  @override
  Widget build(BuildContext context) {
    const categories = [
      (icon: Icons.water_drop_outlined, label: 'Exterior', note: 'Wash & dry'),
      (icon: Icons.airline_seat_recline_normal_rounded, label: 'Interior', note: 'Deep clean'),
      (icon: Icons.auto_awesome_rounded, label: 'Full detail', note: 'Inside & out'),
      (icon: Icons.bolt_rounded, label: 'Express', note: 'Quick refresh'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 520;
        final itemWidth = wide
            ? (constraints.maxWidth - (AppSpacing.md * 3)) / 4
            : (constraints.maxWidth - AppSpacing.md) / 2;

        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final c in categories)
              SizedBox(
                width: itemWidth,
                child: AppCard(
                  onTap: onCategoryTap,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppIconTile(
                        icon: c.icon,
                        size: 42,
                        iconSize: AppIconSizes.md,
                        backgroundColor: AppColors.silverLight,
                        foregroundColor: AppColors.royalBlue,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        c.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.note,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.onBookNow});

  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.silverMist,
      borderColor: AppColors.silver,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIconTile(
            icon: Icons.local_offer_outlined,
            backgroundColor: AppColors.royalBlue,
            foregroundColor: Colors.white,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'First wash perk',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Book your doorstep wash today and enjoy a premium ShineOn finish with free interior wipe-down.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: onBookNow,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Book this offer'),
                ),
              ],
            ),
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
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: AppColors.royalBlue),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Loved by local drivers',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.navy, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.verified_outlined,
              color: AppColors.steel,
              size: 19,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text('Easy booking', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ],
    );
  }
}
