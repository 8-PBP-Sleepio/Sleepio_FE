// lib/models/room_model.dart
class RoomModel {
  final int id;
  final int hotelId;
  final int roomTypeId;
  final String title;
  final String description;
  final int pricePerNight;
  final int availableRoom;
  final String roomTypeName; // ← dari room_types.name

  RoomModel({
    required this.id,
    required this.hotelId,
    required this.roomTypeId,
    required this.title,
    required this.description,
    required this.pricePerNight,
    required this.availableRoom,
    required this.roomTypeName,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    // 🔥 Ambil room_type.name dari relasi
    String typeName = "Room";

    if (json["room_type"] != null && json["room_type"]["name"] != null) {
      typeName = json["room_type"]["name"];
    } else {
      // Fallback: pakai title dari rooms atau default
      typeName = json["title"] ?? "Room";
    }

    return RoomModel(
      id: json["id"],
      hotelId: json["hotel_id"],
      roomTypeId: json["room_type_id"] ?? 0,
      title: json["title"] ?? "",
      description: json["description"] ?? "",
      pricePerNight: _parseInt(json["price_per_night"]),
      availableRoom: json["available_room"] ?? 0,
      roomTypeName: typeName,
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      return int.parse(double.parse(value).toStringAsFixed(0));
    }
    if (value is double) return value.toInt();
    return 0;
  }
}
