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
  final int sampleRoomId; // 🔥 TAMBAHKAN FIELD INI

  RoomTypeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.minPrice,
    required this.maxPrice,
    required this.capacity,
    required this.availableRooms,
    this.images = const [],
    required this.sampleRoomId, // 🔥 TAMBAHKAN
  });

  factory RoomTypeModel.fromJson(Map<String, dynamic> json) => RoomTypeModel(
    id: json["id"],
    name: json["name"],
    description: json["description"] ?? "",
    minPrice: _parseInt(json["min_price"]),
    maxPrice: _parseInt(json["max_price"]),
    capacity: json["capacity"] ?? 2,
    availableRooms: _parseInt(json["available_rooms"]),
    images: json["images"] != null ? List<String>.from(json["images"]) : [],
    sampleRoomId: json["sample_room_id"] ?? 0, // 🔥 TAMBAHKAN
  );

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      return int.parse(double.parse(value).toStringAsFixed(0));
    }
    if (value is double) return value.toInt();
    return 0;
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
