import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class PackageDetailScreen extends StatefulWidget {
  const PackageDetailScreen({
    required this.service,
    required this.onBookNow,
    super.key,
  });

  final CarWashService service;
  final ValueChanged<CarWashService> onBookNow;

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  bool _selected = false;

  void _selectPackage() {
    setState(() => _selected = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.service.name} package selected.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _bookNow() {
    widget.onBookNow(widget.service);
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    return Scaffold(
      appBar: AppBar(title: const Text('Package details')),
      body: AppPage(
        maxWidth: 860,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.panel),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: Image.network(
                  service.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.silverLight,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.local_car_wash_rounded,
                      size: AppIconSizes.xxl,
                      color: AppColors.royalBlue,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppBadge(
                        label: service.category.toUpperCase(),
                        backgroundColor: AppColors.silverLight,
                        foregroundColor: AppColors.royalBlue,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        service.name,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        service.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${service.price}',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppColors.royalBlue,
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${service.durationMinutes} min',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppResponsiveGrid(
              breakpoint: 700,
              children: [
                _InfoListCard(
                  title: 'Included services',
                  icon: Icons.check_circle_rounded,
                  iconColor: AppColors.success,
                  items: service.inclusions.isNotEmpty
                      ? service.inclusions
                      : service.features,
                ),
                _InfoListCard(
                  title: 'Exclusions',
                  icon: Icons.remove_circle_outline_rounded,
                  iconColor: AppColors.steel,
                  items: service.exclusions,
                  emptyText: 'No major exclusions for this package.',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            AppCard(
              color: AppColors.silverMist,
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  const Icon(Icons.schedule_rounded, color: AppColors.royalBlue),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Estimated duration: ${service.durationMinutes} minutes. Final time may vary by vehicle condition.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (_selected)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AppCard(
                  color: AppColors.successLight,
                  borderColor: AppColors.success.withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: AppColors.success),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          '${service.name} selected. Ready to book.',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.deepBlue,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            AppButton(
              label: _selected ? 'Selected package' : 'Select package',
              icon: _selected ? Icons.check_circle_rounded : Icons.check_rounded,
              variant:
                  _selected ? AppButtonVariant.secondary : AppButtonVariant.outline,
              onPressed: _selected ? null : _selectPackage,
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Book now',
              icon: Icons.calendar_month_rounded,
              onPressed: _bookNow,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

class _InfoListCard extends StatelessWidget {
  const _InfoListCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
    this.emptyText,
  });

  final String title;
  final IconData icon;
  final Color iconColor;
  final List<String> items;
  final String? emptyText;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (items.isEmpty)
            Text(
              emptyText ?? 'None.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(icon, size: 18, color: iconColor),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        item,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.deepBlue,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
