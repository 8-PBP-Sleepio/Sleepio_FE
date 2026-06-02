// lib/models/addon_model.dart
class AddonModel {
  final int id;
  final String title;
  final int price;
  int qty;

  AddonModel({
    required this.id,
    required this.title,
    required this.price,
    this.qty = 0,
  });

  factory AddonModel.fromJson(Map<String, dynamic> json) {
    print("🟡 Parsing addon JSON: ${json['name']}");
    return AddonModel(
      id: json["id"],
      title: json["name"],
      price: _parseInt(json["price"]),
      qty: 0,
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
