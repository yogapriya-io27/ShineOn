class CarWashService {
  const CarWashService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
  });

  final String id;
  final String name;
  final String description;
  final int price;
  final int durationMinutes;
}
