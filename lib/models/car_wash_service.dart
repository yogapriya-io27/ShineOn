class CarWashService {
  const CarWashService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.imageUrl,
    required this.features,
    this.inclusions = const [],
    this.exclusions = const [],
    this.category = '',
  });

  final String id;
  final String name;
  final String description;
  final int price;
  final int durationMinutes;
  final String imageUrl;
  final List<String> features;
  final List<String> inclusions;
  final List<String> exclusions;
  final String category;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'price': price,
        'durationMinutes': durationMinutes,
        'imageUrl': imageUrl,
        'features': features,
        'inclusions': inclusions,
        'exclusions': exclusions,
        'category': category,
      };

  static CarWashService fromJson(Map<String, dynamic> json) {
    final featuresRaw = json['features'];
    final inclusionsRaw = json['inclusions'];
    final exclusionsRaw = json['exclusions'];
    final features = featuresRaw is List
        ? featuresRaw.whereType<String>().toList()
        : const <String>[];
    return CarWashService(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
      imageUrl: json['imageUrl'] as String? ?? '',
      features: features,
      inclusions: inclusionsRaw is List
          ? inclusionsRaw.whereType<String>().toList()
          : features,
      exclusions: exclusionsRaw is List
          ? exclusionsRaw.whereType<String>().toList()
          : const <String>[],
      category: json['category'] as String? ?? '',
    );
  }
}
