import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/screens/package_detail_screen.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({
    required this.onBook,
    this.services = const [],
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    super.key,
  });

  final ValueChanged<CarWashService> onBook;
  final List<CarWashService> services;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String? _selectedServiceId;

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    final selected = services.where((s) => s.id == _selectedServiceId).toList();
    final selectedService = selected.isNotEmpty ? selected.first : null;

    return AppPage(
      maxWidth: 980,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        children: [
          Text(
            'Find your shine',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Every wash is finished with care. Choose the refresh that fits your day.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.xxl),
          if (widget.isLoading && services.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.section),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.royalBlue),
              ),
            )
          else if (widget.errorMessage != null && services.isEmpty)
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: 'Try again',
                    expanded: false,
                    onPressed: widget.onRetry,
                  ),
                ],
              ),
            )
          else ...[
            AppResponsiveGrid(
              breakpoint: 760,
              children: [
                for (final service in services)
                  _ServiceDetailCard(
                    service: service,
                    selected: service.id == _selectedServiceId,
                    onSelect: () =>
                        setState(() => _selectedServiceId = service.id),
                    onBook: () => widget.onBook(service),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            if (selectedService != null)
              AppCard(
                color: AppColors.royalBlue.withValues(alpha: 0.05),
                borderColor: AppColors.royalBlue.withValues(alpha: 0.25),
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.royalBlue,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Selected: ${selectedService.name} (₹${selectedService.price})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppButton(
                      label: 'Book selected',
                      expanded: false,
                      onPressed: () => widget.onBook(selectedService),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'All prices are in INR (₹). Services are loaded from the ShineOn backend catalog and confirmed when you book.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _ServiceDetailCard extends StatelessWidget {
  const _ServiceDetailCard({
    required this.service,
    required this.selected,
    required this.onSelect,
    required this.onBook,
  });

  final CarWashService service;
  final bool selected;
  final VoidCallback onSelect;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onSelect,
      padding: EdgeInsets.zero,
      borderColor: selected ? AppColors.royalBlue : AppColors.border,
      elevated: selected,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.card - 1),
            ),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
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
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(
                        color: AppColors.silverLight,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.royalBlue,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: AppSpacing.sm,
                    left: AppSpacing.sm,
                    child: AppBadge(
                      label: service.category.toUpperCase(),
                      backgroundColor: Colors.white.withValues(alpha: 0.92),
                      foregroundColor: AppColors.deepBlue,
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.royalBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        service.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '₹${service.price}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.royalBlue,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${service.durationMinutes} min • Doorstep service',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.steel,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  service.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                for (final feature in service.features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.check_circle_outline_rounded,
                            size: 16,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            feature,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: AppColors.deepBlue,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: selected ? 'Book this service' : 'Select service',
                        variant: selected
                            ? AppButtonVariant.primary
                            : AppButtonVariant.outline,
                        onPressed: selected ? onBook : onSelect,
                        icon: selected
                            ? Icons.calendar_month_rounded
                            : Icons.touch_app_outlined,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => PackageDetailScreen(
                              service: service,
                              onBookNow: (_) {
                                Navigator.of(context).pop();
                                onBook();
                              },
                            ),
                          ),
                        );
                      },
                      child: const Text('Details'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
