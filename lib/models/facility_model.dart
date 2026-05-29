// lib/models/facility_model.dart
class FacilityModel {
  final int id;
  final String name;
  final String? icon;

  FacilityModel({required this.id, required this.name, this.icon});

  factory FacilityModel.fromJson(Map<String, dynamic> json) =>
      FacilityModel(id: json["id"], name: json["name"], icon: json["icon"]);

  Map<String, dynamic> toJson() => {"id": id, "name": name, "icon": icon};
}
