class Store {
  final int? id;
  final String name;
  final String? city;
  final String address;
  final String phone;
  final String description;
  final double latitude;
  final double longitude;

  Store({
    this.id, 
    required this.name,
    required this.city,
    required this.address,
    required this.phone,
    required this.description,
    required this.latitude,
    required this.longitude,
  });

  factory Store.fromMap(Map<String, dynamic> json) => Store(
    id: json['id'],
    name: json['name'],
    city: json['city'],
    address: json['address'] ?? '',
    phone: json['phone'] ?? '',
    description: json['description'] ?? '',
    latitude: json['latitude'] ?? 0.0,
    longitude: json['longitude'] ?? 0.0,
  );

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'city': city,
      'address': address,
      'phone': phone,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}