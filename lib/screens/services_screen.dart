import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/models/car_wash_service.dart';
import 'package:shineon_car_wash/services/service_catalog.dart';
import 'package:shineon_car_wash/utils/app_theme.dart';
import 'package:shineon_car_wash/widgets/app_components.dart';
import 'package:shineon_car_wash/widgets/service_card.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({required this.onBook, super.key});

  final ValueChanged<CarWashService> onBook;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      maxWidth: 860,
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
          AppResponsiveGrid(
            children: [
              for (final service in serviceCatalog)
                ServiceCard(service: service, onTap: () => onBook(service)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'All prices are in USD. Your appointment is confirmed when you book.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
