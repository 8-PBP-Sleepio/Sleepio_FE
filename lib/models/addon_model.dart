// Model ini menyimpan data add-on yang bisa dipilih saat booking.
class AddonModel {
  final int id; // ID add-on dari backend.
  final String title; // Nama add-on yang ditampilkan ke user.
  final int price; // Harga satuan add-on.
  int qty; // Jumlah add-on yang dipilih user.

  AddonModel({
    required this.id, // ID wajib diisi.
    required this.title, // Nama add-on wajib diisi.
    required this.price, // Harga add-on wajib diisi.
    this.qty = 0, // Default jumlah add-on adalah 0.
  });

  factory AddonModel.fromJson(Map<String, dynamic> json) {
    // Mengubah response JSON dari backend menjadi AddonModel.
    return AddonModel(
      id: json["id"], // Ambil ID add-on.
      title: json["name"], // Ambil nama add-on dari field name.
      price: _parseInt(json["price"]), // Ubah harga menjadi int.
      qty: 0, // Saat pertama dibuat, add-on belum dipilih.
    );
  }

  static int _parseInt(dynamic value) {
    // Helper untuk membaca angka dari int, double, atau string.
    if (value is int) return value; // Jika sudah int, langsung kembalikan.
    if (value is String) {
      // Jika string, parse dulu sebagai double lalu bulatkan ke int.
      return int.parse(double.parse(value).toStringAsFixed(0));
    }
    if (value is double) return value.toInt(); // Jika double, ubah ke int.
    return 0; // Nilai fallback jika tipe tidak dikenali.
  }
}
