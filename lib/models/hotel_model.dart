import '../utils/location_utils.dart';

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
  final bool isWishlisted;
  final int? wishlistId;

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
    this.isWishlisted = false,
    this.wishlistId,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    final coordinates = LocationUtils.coordinateFromJson(json);

    return HotelModel(
      id: _parseInt(json["id"]),
      name: _parseString(json["name"]),
      description: _parseString(json["description"]),
      address: _parseString(json["address"]),
      city: _parseString(json["city"]),
      latitude: coordinates?.latitude,
      longitude: coordinates?.longitude,
      thumbnail: _parseThumbnail(json),
      averageRating: _parseDouble(json["average_rating"]),
      isWishlisted: _parseBool(json["is_wishlisted"]),
      wishlistId: _parseNullableInt(json["wishlist_id"]),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    final parsed = _parseInt(value);
    return parsed == 0 ? null : parsed;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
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

  static String? _parseThumbnail(Map<String, dynamic> json) {
    final thumbnail = _parseStringOrNull(json["thumbnail"]);
    if (thumbnail != null) return thumbnail;

    final images = json["hotel_images"];
    if (images is List && images.isNotEmpty) {
      final firstImage = images.first;
      if (firstImage is Map) {
        return _parseStringOrNull(firstImage["image_url"]);
      }
    }

    return null;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    final normalized = value?.toString().toLowerCase().trim();
    return normalized == 'true' || normalized == '1';
  }
}
