class AppLocation {
  final String address;
  final String city;
  final String region;
  final double? latitude;
  final double? longitude;

  const AppLocation({
    required this.address,
    required this.city,
    required this.region,
    this.latitude,
    this.longitude,
  });

  String get displayName =>
      [city, region].where((part) => part.isNotEmpty).join(', ');

  AppLocation copyWith({
    String? address,
    String? city,
    String? region,
    double? latitude,
    double? longitude,
  }) => AppLocation(
    address: address ?? this.address,
    city: city ?? this.city,
    region: region ?? this.region,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
  );

  factory AppLocation.fromJson(Map<String, dynamic> json) => AppLocation(
    address: json['address'] as String? ?? '',
    city: json['city'] as String? ?? '',
    region: json['region'] as String? ?? '',
    latitude: (json['latitude'] as num?)?.toDouble(),
    longitude: (json['longitude'] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'address': address,
    'city': city,
    'region': region,
    'latitude': latitude,
    'longitude': longitude,
  };
}
