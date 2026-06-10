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

  factory HotelModel.fromJson(Map<String, dynamic> json) => HotelModel(
    id: _parseInt(json["id"]), // ← pake method parsing yang aman
    name: _parseString(json["name"]),
    description: _parseString(json["description"]),
    address: _parseString(json["address"]),
    city: _parseString(json["city"]),
    latitude: _parseDoubleOrNull(json["latitude"]),
    longitude: _parseDoubleOrNull(json["longitude"]),
    thumbnail: _parseStringOrNull(json["thumbnail"]),
    averageRating: _parseDouble(json["average_rating"]),
  );

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static double? _parseDoubleOrNull(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String && value.trim().isNotEmpty) {
      return double.tryParse(value);
    }
    return null;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static String? _parseStringOrNull(dynamic value) {
    if (value == null) return null;
    final str = value.toString();
    return str.isEmpty ? null : str;
  }
}
