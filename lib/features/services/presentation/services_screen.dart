import 'package:material_ui/material_ui.dart';
import 'package:shineon_car_wash/features/services/data/service_catalog.dart';
import 'package:shineon_car_wash/features/services/domain/car_wash_service.dart';
import 'package:shineon_car_wash/features/services/presentation/widgets/service_card.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({required this.onBook, super.key});

  final ValueChanged<CarWashService> onBook;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        children: [
          Text(
            'Find your shine',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Every wash is finished with care. Choose the refresh that fits your day.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          for (final service in serviceCatalog) ...[
            ServiceCard(service: service, onTap: () => onBook(service)),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Text(
            'All prices are in USD. Your appointment is confirmed when you book.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
