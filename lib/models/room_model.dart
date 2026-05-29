// lib/models/room_model.dart
class RoomModel {
  final int id;
  final int hotelId;
  final String title;
  final String description;
  final int pricePerNight;
  final int availableRoom;

  RoomModel({
    required this.id,
    required this.hotelId,
    required this.title,
    required this.description,
    required this.pricePerNight,
    required this.availableRoom,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    print("🟡 Parsing room JSON: ${json['title']}");
    return RoomModel(
      id: json["id"] as int,
      hotelId: json["hotel_id"] as int,
      title: json["title"] as String,
      description: json["description"] as String,
      pricePerNight: _parseInt(json["price_per_night"]),
      availableRoom: json["available_room"] ?? 0,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) {
      return int.parse(double.parse(value).toStringAsFixed(0));
    }
    if (value is double) return value.toInt();
    return 0;
  }
}
