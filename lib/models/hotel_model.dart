// lib/models/hotel_model.dart
class HotelModel {
  final int id;
  final String name;
  final String description;
  final String address;
  final String city;
  final String? thumbnail;
  final double averageRating;

  HotelModel({
    required this.id,
    required this.name,
    required this.description,
    required this.address,
    required this.city,
    this.thumbnail,
    required this.averageRating,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) => HotelModel(
    id: json["id"],
    name: json["name"],
    description: json["description"],
    address: json["address"],
    city: json["city"],
    thumbnail: json["thumbnail"],
    averageRating: _parseDouble(json["average_rating"]),
  );

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.parse(value);
    return 0.0;
  }
}
