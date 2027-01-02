import 'package:shineon_car_wash/models/car_wash_service.dart';

/// Backend contract for loading ShineOn service catalog data.
abstract class ServiceBackend {
  Future<List<CarWashService>> fetchServices();
  Future<CarWashService> upsertService(CarWashService service);
  Future<void> deleteService(String serviceId);
}

/// Local backend implementation serving the managed service catalog.
///
/// Replace with a remote HTTP/Firebase/Supabase backend in production.
class LocalServiceBackend implements ServiceBackend {
  LocalServiceBackend();

  final List<CarWashService> _records = <CarWashService>[
    const CarWashService(
      id: 'quick-rinse',
      name: 'Quick Rinse',
      category: 'Exterior',
      description: 'A speedy exterior wash and dry for a fresh everyday shine.',
      price: 399,
      durationMinutes: 20,
      imageUrl:
          'https://images.unsplash.com/photo-1607860108855-64acf2078ed9?auto=format&fit=crop&w=1200&q=80',
      features: <String>[
        'Exterior hand wash',
        'Gentle foam rinse',
        'Spot-free hand dry',
      ],
      inclusions: <String>[
        'Exterior hand wash',
        'Gentle foam rinse',
        'Spot-free hand dry',
        'Quick exterior inspection',
      ],
      exclusions: <String>[
        'Interior vacuuming',
        'Wheel deep clean',
        'Wax or polish treatment',
      ],
    ),
    const CarWashService(
      id: 'shine-and-go',
      name: 'Shine & Go',
      category: 'Express',
      description:
          'Exterior wash, wheels, and hand dry - the perfect quick refresh.',
      price: 699,
      durationMinutes: 35,
      imageUrl:
          'https://images.unsplash.com/photo-1520340356584-f9917d1eea6f?auto=format&fit=crop&w=1200&q=80',
      features: <String>[
        'Everything in Quick Rinse',
        'Wheel & tire clean',
        'Window wipe-down',
        'Light trim shine',
      ],
      inclusions: <String>[
        'Everything in Quick Rinse',
        'Wheel & tire clean',
        'Exterior window wipe-down',
        'Light trim shine',
      ],
      exclusions: <String>[
        'Interior vacuuming',
        'Deep stain removal',
        'Engine bay cleaning',
      ],
    ),
    const CarWashService(
      id: 'complete-detail',
      name: 'Complete Detail',
      category: 'Full detail',
      description:
          'A full interior and exterior refresh that leaves your car feeling new.',
      price: 1499,
      durationMinutes: 75,
      imageUrl:
          'https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1200&q=80',
      features: <String>[
        'Everything in Shine & Go',
        'Interior vacuum',
        'Dashboard & console wipe',
        'Interior & exterior glass',
      ],
      inclusions: <String>[
        'Everything in Shine & Go',
        'Interior vacuum',
        'Dashboard & console wipe',
        'Interior & exterior glass clean',
        'Door jamb wipe-down',
      ],
      exclusions: <String>[
        'Paint correction',
        'Ceramic coating',
        'Engine bay detailing',
      ],
    ),
  ];

  @override
  Future<List<CarWashService>> fetchServices() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return List<CarWashService>.unmodifiable(_records);
  }

  @override
  Future<CarWashService> upsertService(CarWashService service) async {
    await Future<void>.value();
    final idx = _records.indexWhere((s) => s.id == service.id);
    if (idx >= 0) {
      _records[idx] = service;
    } else {
      _records.add(service);
    }
    return service;
  }

  @override
  Future<void> deleteService(String serviceId) async {
    await Future<void>.value();
    _records.removeWhere((s) => s.id == serviceId);
  }
}

final ServiceBackend defaultServiceBackend = LocalServiceBackend();
