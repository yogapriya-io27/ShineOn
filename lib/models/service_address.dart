class ServiceAddress {
  const ServiceAddress({
    required this.id,
    required this.houseNumber,
    required this.street,
    required this.city,
    required this.pincode,
    this.locationDetails = '',
  });

  final String id;
  final String houseNumber;
  final String street;
  final String city;
  final String pincode;
  final String locationDetails;

  String get line1 => '$houseNumber, $street';
  String get line2 => '$city - $pincode';
  String get summary => locationDetails.trim().isEmpty
      ? '$line1, $line2'
      : '$line1, $line2 (${locationDetails.trim()})';

  ServiceAddress copyWith({
    String? houseNumber,
    String? street,
    String? city,
    String? pincode,
    String? locationDetails,
  }) {
    return ServiceAddress(
      id: id,
      houseNumber: houseNumber ?? this.houseNumber,
      street: street ?? this.street,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      locationDetails: locationDetails ?? this.locationDetails,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'houseNumber': houseNumber,
        'street': street,
        'city': city,
        'pincode': pincode,
        'locationDetails': locationDetails,
      };

  static ServiceAddress? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id is! String || id.isEmpty) return null;
    String s(String key) => (json[key] is String) ? json[key] as String : '';
    return ServiceAddress(
      id: id,
      houseNumber: s('houseNumber'),
      street: s('street'),
      city: s('city'),
      pincode: s('pincode'),
      locationDetails: s('locationDetails'),
    );
  }
}
