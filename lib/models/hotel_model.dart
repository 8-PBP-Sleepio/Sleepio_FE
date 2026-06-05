// lib/models/hotel_model.dart
class HotelModel {
  final int id;
  final String name;
  final String description;
  final String address;
  final String city;
  final double? latitude;
  final double? longitude;
  final String? thumbnail;
  final double averageRating;

  HotelModel({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    this.latitude,
    this.longitude,
    this.thumbnail,
    required this.averageRating,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    print('LATITUDE = ${json['latitude']}');
    print('LATITUDE TYPE = ${json['latitude'].runtimeType}');

    print('LONGITUDE = ${json['longitude']}');
    print('LONGITUDE TYPE = ${json['longitude'].runtimeType}');

    return HotelModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      address: json['address'],
      city: json['city'],
      latitude: _parseNullableDouble(json['latitude']),
      longitude: _parseNullableDouble(json['longitude']),
      thumbnail: json['thumbnail'],
      averageRating: _parseDouble(json['average_rating']),
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.parse(value);
    return 0.0;
  }

  static double? _parseNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String && value.trim().isNotEmpty) {
      return double.tryParse(value);
    }
    return null;
  }
}
