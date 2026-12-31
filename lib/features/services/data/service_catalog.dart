import 'package:shineon_car_wash/features/services/domain/car_wash_service.dart';

const serviceCatalog = <CarWashService>[
  CarWashService(
    id: 'quick-rinse',
    name: 'Quick Rinse',
    description: 'A speedy exterior wash and dry.',
    price: 15,
    durationMinutes: 20,
  ),
  CarWashService(
    id: 'shine-and-go',
    name: 'Shine & Go',
    description: 'Exterior wash, wheels, and hand dry.',
    price: 25,
    durationMinutes: 35,
  ),
  CarWashService(
    id: 'complete-detail',
    name: 'Complete Detail',
    description: 'A full interior and exterior refresh.',
    price: 55,
    durationMinutes: 75,
  ),
];
