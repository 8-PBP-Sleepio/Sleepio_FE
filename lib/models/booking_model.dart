class BookingModel { // Model utama untuk data booking.
  final int id; // ID booking.
  final String bookingCode; // Kode booking.
  final int userId; // ID user pemilik booking.
  final int roomId; // ID kamar yang dipesan.
  final DateTime checkIn; // Tanggal check-in.
  final DateTime checkOut; // Tanggal check-out.
  final int totalNight; // Total malam menginap.
  final int guestTotal; // Jumlah tamu.
  final int subtotal; // Subtotal harga kamar.
  final int adminFee; // Biaya admin.
  final int totalPrice; // Total harga akhir.
  final String status; // Status booking.
  final String? qrCode; // Data QR code jika tersedia.
  final String? pdfReceipt; // Link atau path receipt PDF jika tersedia.
  final List<BookingAddonModel> addons; // Daftar add-on pada booking.

  BookingModel({ // Constructor untuk membuat objek BookingModel.
    required this.id, // Wajib isi ID booking.
    required this.bookingCode, // Wajib isi kode booking.
    required this.userId, // Wajib isi ID user.
    required this.roomId, // Wajib isi ID kamar.
    required this.checkIn, // Wajib isi tanggal check-in.
    required this.checkOut, // Wajib isi tanggal check-out.
    required this.totalNight, // Wajib isi total malam.
    required this.guestTotal, // Wajib isi jumlah tamu.
    required this.subtotal, // Wajib isi subtotal.
    required this.adminFee, // Wajib isi biaya admin.
    required this.totalPrice, // Wajib isi total harga.
    required this.status, // Wajib isi status booking.
    this.qrCode, // QR code boleh kosong.
    this.pdfReceipt, // PDF receipt boleh kosong.
    this.addons = const [], // Default add-on kosong.
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) => BookingModel( // Membuat model dari JSON API.
    id: json["id"], // Ambil ID booking dari JSON.
    bookingCode: json["booking_code"], // Ambil kode booking dari JSON.
    userId: json["user_id"], // Ambil ID user dari JSON.
    roomId: json["room_id"], // Ambil ID kamar dari JSON.
    checkIn: DateTime.parse(json["check_in"]), // Parse tanggal check-in.
    checkOut: DateTime.parse(json["check_out"]), // Parse tanggal check-out.
    totalNight: json["total_night"], // Ambil total malam.
    guestTotal: json["guest_total"], // Ambil jumlah tamu.
    subtotal: _toInt(json["subtotal"]), // Ubah subtotal menjadi int.
    adminFee: _toInt(json["admin_fee"]), // Ubah biaya admin menjadi int.
    totalPrice: _toInt(json["total_price"]), // Ubah total harga menjadi int.
    status: json["status"], // Ambil status booking.
    qrCode: json["qr_code"], // Ambil QR code jika ada.
    pdfReceipt: json["pdf_receipt"], // Ambil PDF receipt jika ada.
    addons: json["addons"] != null // Cek apakah add-on tersedia.
        ? (json["addons"] as List) // Baca add-on sebagai List.
              .map((e) => BookingAddonModel.fromJson(e)) // Ubah tiap item menjadi model.
              .toList() // Jadikan hasil map sebagai List.
        : [], // Gunakan list kosong jika tidak ada add-on.
  );

  static int _toInt(dynamic value) { // Helper untuk mengubah nilai harga menjadi int.
    if (value == null) return 0; // Nilai kosong dianggap 0.
    if (value is int) return value; // Langsung kembalikan jika sudah int.
    if (value is String) { // Tangani harga yang dikirim sebagai String.
      final cleanValue = value.replaceAll('.', '').replaceAll(',', ''); // Hapus pemisah angka.
      return int.parse(double.parse(cleanValue).toStringAsFixed(0)); // Parse ke int tanpa desimal.
    }
    if (value is double) return value.toInt(); // Ubah double menjadi int.
    return 0; // Default jika tipe tidak dikenali.
  }
}

class BookingAddonModel { // Model untuk add-on yang menempel pada booking.
  final int id; // ID data add-on booking.
  final int bookingId; // ID booking pemilik add-on.
  final int addonId; // ID master add-on.
  final int quantity; // Jumlah add-on.
  final int subtotal; // Subtotal harga add-on.
  final String? addonName; // Nama add-on jika tersedia.

  BookingAddonModel({ // Constructor untuk BookingAddonModel.
    required this.id, // Wajib isi ID data add-on booking.
    required this.bookingId, // Wajib isi ID booking.
    required this.addonId, // Wajib isi ID add-on.
    required this.quantity, // Wajib isi jumlah add-on.
    required this.subtotal, // Wajib isi subtotal add-on.
    this.addonName, // Nama add-on boleh kosong.
  });

  factory BookingAddonModel.fromJson(Map<String, dynamic> json) => // Membuat model add-on dari JSON.
      BookingAddonModel( // Bangun objek BookingAddonModel.
        id: json["id"], // Ambil ID data add-on booking.
        bookingId: json["booking_id"], // Ambil ID booking.
        addonId: json["addon_id"], // Ambil ID add-on.
        quantity: json["qty"], // Ambil jumlah add-on.
        subtotal: _toInt(json["subtotal"]), // Ubah subtotal menjadi int.
        addonName: json["addon_name"], // Ambil nama add-on jika ada.
      );

  static int _toInt(dynamic value) { // Helper untuk mengubah nilai harga menjadi int.
    if (value == null) return 0; // Nilai kosong dianggap 0.
    if (value is int) return value; // Langsung kembalikan jika sudah int.
    if (value is String) { // Tangani harga yang dikirim sebagai String.
      final cleanValue = value.replaceAll('.', '').replaceAll(',', ''); // Hapus pemisah angka.
      return int.parse(double.parse(cleanValue).toStringAsFixed(0)); // Parse ke int tanpa desimal.
    }
    return 0; // Default jika tipe tidak dikenali.
  }
}
