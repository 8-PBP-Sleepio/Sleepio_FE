import 'package:intl/intl.dart'; // Formatter untuk menampilkan harga Rupiah.

// Model ini menyimpan data tipe kamar yang dipakai di halaman booking.
class RoomTypeModel {
  final int id; // ID tipe kamar.
  final String name; // Nama tipe kamar.
  final String description; // Deskripsi tipe kamar.
  final int minPrice; // Harga terendah untuk tipe kamar.
  final int maxPrice; // Harga tertinggi untuk tipe kamar.
  final int capacity; // Kapasitas maksimal tamu.
  final int availableRooms; // Jumlah kamar yang masih tersedia.
  final List<String> images; // Daftar gambar kamar.
  final int sampleRoomId; // ID kamar contoh yang dipakai untuk booking.

  RoomTypeModel({
    required this.id, // ID wajib diisi.
    required this.name, // Nama wajib diisi.
    required this.description, // Deskripsi wajib diisi.
    required this.minPrice, // Harga minimal wajib diisi.
    required this.maxPrice, // Harga maksimal wajib diisi.
    required this.capacity, // Kapasitas wajib diisi.
    required this.availableRooms, // Jumlah tersedia wajib diisi.
    this.images = const [], // Default gambar kosong.
    required this.sampleRoomId, // Sample room wajib diisi.
  });

  factory RoomTypeModel.fromJson(Map<String, dynamic> json) {
    // Mengubah JSON backend menjadi RoomTypeModel.
    return RoomTypeModel(
      id: _parseInt(json["id"] ?? json["room_type_id"]), // Ambil ID tipe kamar.
      name: _readString(
        json["name"] ?? json["title"] ?? json["room_type"]?["name"],
        fallback: "Room",
      ), // Ambil nama dari beberapa kemungkinan field.
      description: _readString(json["description"]), // Ambil deskripsi kamar.
      minPrice: _parseInt(json["min_price"] ?? json["price_per_night"]), // Ambil harga minimal.
      maxPrice: _parseInt(
        json["max_price"] ?? json["min_price"] ?? json["price_per_night"],
      ), // Ambil harga maksimal.
      capacity: _parseInt(json["capacity"], fallback: 2), // Ambil kapasitas, default 2.
      availableRooms: _parseInt(
        json["available_rooms"] ?? json["available_room"],
        fallback: 1,
      ), // Ambil jumlah kamar tersedia.
      images: _parseImages(json), // Ambil daftar gambar.
      sampleRoomId: _parseInt(json["sample_room_id"] ?? json["room_id"]), // Ambil ID kamar untuk booking.
    );
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    // Helper untuk membaca angka dengan fallback.
    if (value == null) return fallback; // Jika null, pakai fallback.
    if (value is int) return value; // Jika int, langsung pakai.
    if (value is double) return value.toInt(); // Jika double, ubah ke int.
    if (value is String) {
      final parsed = double.tryParse(value); // Parse string angka.
      return parsed?.toInt() ?? fallback; // Pakai hasil parse atau fallback.
    }
    return fallback; // Fallback jika tipe tidak dikenali.
  }

  static String _readString(dynamic value, {String fallback = ""}) {
    // Helper untuk membaca string yang aman dari null.
    final text = value?.toString().trim(); // Ubah nilai menjadi teks dan trim.
    if (text == null || text.isEmpty) return fallback; // Pakai fallback jika kosong.
    return text; // Kembalikan teks valid.
  }

  static List<String> _parseImages(Map<String, dynamic> json) {
    // Helper untuk membaca gambar dari beberapa bentuk response backend.
    final images = json["images"]; // Ambil field images.
    if (images is List) {
      return images.map((image) => image.toString()).toList(); // Ubah semua gambar menjadi string.
    }

    final roomImages = json["room_images"]; // Ambil field room_images jika ada.
    if (roomImages is List) {
      return roomImages
          .map((image) {
            if (image is Map<String, dynamic>) {
              return image["image_url"]?.toString() ?? ""; // Ambil image_url dari object.
            }
            return image.toString(); // Jika bukan object, jadikan string.
          })
          .where((image) => image.isNotEmpty) // Buang URL gambar kosong.
          .toList();
    }

    return const []; // Default jika tidak ada gambar.
  }

  String get priceRange {
    // Getter untuk menampilkan rentang harga kamar.
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ); // Formatter Rupiah.
    if (minPrice == maxPrice) {
      return formatter.format(minPrice); // Jika harga sama, tampilkan satu harga.
    }
    return '${formatter.format(minPrice)} - ${formatter.format(maxPrice)}'; // Jika beda, tampilkan rentang.
  }
}
