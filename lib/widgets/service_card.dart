import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    required this.service,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  final CarWashService service;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderColor: selected ? AppColors.royalBlue : AppColors.border,
      child: Row(
        children: [
          AppIconTile(
            icon: _iconFor(service.id),
            backgroundColor: AppColors.silverLight,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  service.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '${service.durationMinutes} min',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.steel,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${service.price}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.deepBlue,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.arrow_forward_ios_rounded,
                size: selected ? 20 : 16,
                color: selected ? AppColors.royalBlue : AppColors.silver,
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String serviceId) {
    return switch (serviceId) {
      'quick-rinse' => Icons.water_drop_outlined,
      'shine-and-go' => Icons.auto_awesome_outlined,
      'complete-detail' => Icons.directions_car_filled_outlined,
      _ => Icons.local_car_wash_outlined,
    };
  }
}
