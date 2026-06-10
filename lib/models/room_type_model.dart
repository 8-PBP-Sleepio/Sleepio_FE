import 'package:intl/intl.dart';

class RoomTypeModel {
  final int id;
  final String name;
  final String description;
  final int minPrice;
  final int maxPrice;
  final int capacity;
  final int availableRooms;
  final List<String> images;
  final int sampleRoomId;

  RoomTypeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.minPrice,
    required this.maxPrice,
    required this.capacity,
    required this.availableRooms,
    this.images = const [],
    required this.sampleRoomId,
  });

  factory RoomTypeModel.fromJson(Map<String, dynamic> json) {
    return RoomTypeModel(
      id: _parseInt(json["id"] ?? json["room_type_id"]),
      name: _readString(
        json["name"] ?? json["title"] ?? json["room_type"]?["name"],
        fallback: "Room",
      ),
      description: _readString(json["description"]),
      minPrice: _parseInt(json["min_price"] ?? json["price_per_night"]),
      maxPrice: _parseInt(
        json["max_price"] ?? json["min_price"] ?? json["price_per_night"],
      ),
      capacity: _parseInt(json["capacity"], fallback: 2),
      availableRooms: _parseInt(
        json["available_rooms"] ?? json["available_room"],
        fallback: 1,
      ),
      images: _parseImages(json),
      sampleRoomId: _parseInt(json["sample_room_id"] ?? json["room_id"]),
    );
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed?.toInt() ?? fallback;
    }
    return fallback;
  }

  static String _readString(dynamic value, {String fallback = ""}) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return fallback;
    return text;
  }

  static List<String> _parseImages(Map<String, dynamic> json) {
    final images = json["images"];
    if (images is List) {
      return images.map((image) => image.toString()).toList();
    }

    final roomImages = json["room_images"];
    if (roomImages is List) {
      return roomImages
          .map((image) {
            if (image is Map<String, dynamic>) {
              return image["image_url"]?.toString() ?? "";
            }
            return image.toString();
          })
          .where((image) => image.isNotEmpty)
          .toList();
    }

    return const [];
  }

  String get priceRange {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    if (minPrice == maxPrice) {
      return formatter.format(minPrice);
    }
    return '${formatter.format(minPrice)} - ${formatter.format(maxPrice)}';
  }
}
