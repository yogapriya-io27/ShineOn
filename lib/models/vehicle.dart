class Vehicle {
  const Vehicle({
    required this.id,
    required this.type,
    required this.brand,
    required this.model,
    required this.registrationNumber,
  });

  final String id;
  final String type;
  final String brand;
  final String model;
  final String registrationNumber;

  String get displayName => '$brand $model'.trim();

  String get summary => '$type • $registrationNumber';

  Vehicle copyWith({
    String? type,
    String? brand,
    String? model,
    String? registrationNumber,
  }) {
    return Vehicle(
      id: id,
      type: type ?? this.type,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      registrationNumber: registrationNumber ?? this.registrationNumber,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'brand': brand,
        'model': model,
        'registrationNumber': registrationNumber,
      };

  static Vehicle? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final type = json['type'];
    final brand = json['brand'];
    final model = json['model'];
    final reg = json['registrationNumber'];
    if (id is! String || id.isEmpty) return null;
    return Vehicle(
      id: id,
      type: type is String ? type : '',
      brand: brand is String ? brand : '',
      model: model is String ? model : '',
      registrationNumber: reg is String ? reg : '',
    );
  }
}
