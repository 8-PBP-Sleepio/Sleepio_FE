import 'package:flutter/material.dart'; // Import widget dasar Flutter.
import 'package:intl/intl.dart'; // Import formatter mata uang.
import '../models/addon_model.dart'; // Import model add-on.
import '../services/auth_service.dart'; // Import service auth untuk data user.
import '../theme/app_colors.dart'; // Import warna tema aplikasi.

class BookingSummary extends StatefulWidget {
  // Widget untuk menampilkan ringkasan booking di halaman checkout.
  final String roomName; // Nama kamar yang dipilih.
  final int nights; // Jumlah malam menginap.
  final int roomPrice; // Harga kamar.
  final int addonPrice; // Total harga add-on.
  final int totalPrice; // Total sebelum admin fee.

  final DateTime checkIn; // Tanggal check-in.
  final DateTime checkOut; // Tanggal check-out.
  final List<AddonModel> selectedAddons; // Daftar add-on yang dipilih user.

  const BookingSummary({
    // Constructor untuk menerima semua data ringkasan.
    super.key, // Key opsional untuk identitas widget di tree Flutter.
    required this.roomName, // Data nama kamar wajib.
    required this.nights, // Data jumlah malam wajib.
    required this.roomPrice, // Data harga kamar wajib.
    required this.addonPrice, // Data harga add-on wajib.
    required this.totalPrice, // Data total harga wajib.
    required this.checkIn, // Data check-in wajib.
    required this.checkOut, // Data check-out wajib.
    required this.selectedAddons, // Data add-on wajib.
  });

  @override
  State<BookingSummary> createState() => _BookingSummaryState(); // State dibutuhkan untuk memuat nomor telepon terbaru.
}

class _BookingSummaryState extends State<BookingSummary> {
  // State untuk menyimpan nomor telepon user.
  String _phone = _readPhone(AuthService.currentSession?.user); // Nomor telepon awal dari session.

  @override
  void initState() {
    // Dipanggil saat widget pertama kali dibuat.
    super.initState(); // Menjalankan initState bawaan Flutter.
    _loadProfilePhone(); // Mengambil nomor telepon terbaru dari profil.
  }

  Future<void> _loadProfilePhone() async {
    // Mengambil nomor telepon dari endpoint profile.
    if (AuthService.currentSession == null) return; // Berhenti jika user belum login.

    try {
      final profile = await AuthService.fetchProfile(); // Ambil data profil user.
      if (!mounted) return; // Hindari setState jika widget sudah hilang.
      setState(() => _phone = _readPhone(profile)); // Update nomor telepon dari profil.
    } catch (_) {
      if (!mounted) return; // Hindari setState jika widget sudah hilang.
      setState(() => _phone = _readPhone(AuthService.currentSession?.user)); // Fallback ke data session.
    }
  }

  static String _readPhone(Map<String, dynamic>? user) {
    // Membaca nomor telepon dari beberapa kemungkinan nama field.
    if (user == null) return ''; // Kembalikan kosong jika data user tidak ada.

    for (final key in const ['phone', 'phone_number', 'no_hp']) {
      final value = user[key]?.toString().trim(); // Ambil nilai field dan hapus spasi.
      if (value != null && value.isNotEmpty && value.toLowerCase() != 'null') {
        return value; // Kembalikan nomor telepon valid pertama.
      }
    }

    return ''; // Kembalikan kosong jika tidak ada nomor valid.
  }

  @override
  Widget build(BuildContext context) {
    // Membuat tampilan ringkasan booking.
    final currency = NumberFormat.currency(
      locale: 'id_ID', // Format angka Indonesia.
      symbol: 'Rp ', // Simbol Rupiah.
      decimalDigits: 0, // Tidak menampilkan desimal.
    );

    final int adminFee = (widget.totalPrice * 0.02).round(); // Hitung admin fee 2%.
    final int grandTotal = widget.totalPrice + adminFee; // Hitung total akhir.

    return Container(
      padding: const EdgeInsets.all(14), // Jarak isi container.
      decoration: BoxDecoration(
        color: Colors.white, // Background putih.
        borderRadius: BorderRadius.circular(8), // Sudut container membulat.
        border: Border.all(color: Colors.grey.shade300), // Border abu-abu.
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // Isi column rata kiri.
        children: [
          const Text(
            "Your Booking", // Judul section booking.
            style: TextStyle(
              color: AppColors.primary, // Warna judul.
              fontWeight: FontWeight.bold, // Judul dibuat tebal.
              fontSize: 14, // Ukuran font judul.
            ),
          ),
          const SizedBox(height: 12), // Spasi bawah judul.

          _bookingRow(
            icon: Icons.calendar_month_outlined, // Ikon tanggal.
            label: "Dates", // Label baris tanggal.
            value:
                "${DateFormat('dd MMM').format(widget.checkIn)} - ${DateFormat('dd MMM yyyy').format(widget.checkOut)}", // Rentang tanggal.
          ),
          _bookingRow(
            icon: Icons.bed_outlined, // Ikon kamar.
            label: "Room Type", // Label tipe kamar.
            value: widget.roomName, // Nama kamar.
          ),

          if (widget.addonPrice > 0) // Tampilkan add-on hanya jika ada add-on berbayar.
            Padding(
              padding: const EdgeInsets.only(bottom: 12), // Spasi bawah baris add-on.
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start, // Isi row rata atas.
                children: [
                  Icon(
                    Icons.add_circle_outline, // Ikon add-on.
                    size: 18, // Ukuran ikon.
                    color: Colors.grey.shade600, // Warna ikon.
                  ),
                  const SizedBox(width: 10), // Spasi antara ikon dan label.
                  const Expanded(
                    child: Text("Add-on", style: TextStyle(fontSize: 13)), // Label add-on.
                  ),
                  Expanded(
                    flex: 2, // Area daftar add-on dibuat lebih lebar.
                    child: widget.selectedAddons.isEmpty
                        ? const Text("-", textAlign: TextAlign.right) // Tampilkan strip jika kosong.
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.end, // Daftar add-on rata kanan.
                            children: widget.selectedAddons.map((addon) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4), // Spasi antar add-on.
                                child: Text(
                                  "${addon.title} x${addon.qty}", // Nama add-on dan jumlah.
                                  textAlign: TextAlign.right, // Teks add-on rata kanan.
                                  style: const TextStyle(fontSize: 12), // Ukuran teks add-on.
                                ),
                              );
                            }).toList(), // Ubah hasil map menjadi list widget.
                          ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 6), // Spasi sebelum phone.
          _bookingRow(
            icon: Icons.phone_outlined, // Ikon telepon.
            label: "Phone", // Label nomor telepon.
            value: _phone.isEmpty ? "-" : _phone, // Nomor telepon atau strip.
          ),

          const SizedBox(height: 14), // Spasi sebelum detail harga.
          const Text(
            "Price Details", // Judul section harga.
            style: TextStyle(
              color: AppColors.primary, // Warna judul harga.
              fontWeight: FontWeight.bold, // Judul harga tebal.
              fontSize: 14, // Ukuran font judul harga.
            ),
          ),
          const SizedBox(height: 12), // Spasi bawah judul harga.

          _priceRow("Room Price", currency.format(widget.roomPrice)), // Baris harga kamar.
          const SizedBox(height: 8), // Spasi antar baris harga.
          _priceRow("Add-ons", currency.format(widget.addonPrice)), // Baris harga add-on.
          const SizedBox(height: 8), // Spasi antar baris harga.
          _priceRow("Subtotal", currency.format(widget.totalPrice)), // Baris subtotal.
          const SizedBox(height: 8), // Spasi antar baris harga.
          _priceRow("Admin Fee", currency.format(adminFee)), // Baris admin fee.
          const SizedBox(height: 8), // Spasi antar baris harga.
          _priceRow("Total Price", currency.format(grandTotal), isBold: true), // Baris total akhir.
        ],
      ),
    );
  }

  Widget _bookingRow({
    // Helper untuk membuat baris info booking.
    required IconData icon, // Ikon di sisi kiri.
    required String label, // Label informasi.
    required String value, // Nilai informasi.
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12), // Spasi bawah tiap baris.
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // Isi row rata atas.
        children: [
          Icon(icon, size: 18, color: Colors.grey.shade600), // Tampilkan ikon.
          const SizedBox(width: 10), // Spasi antara ikon dan label.
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 13)), // Label mengambil ruang kosong.
          ),
          Text(value, style: const TextStyle(fontSize: 13)), // Nilai terdorong ke kanan.
        ],
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isBold = false}) {
    // Helper untuk membuat baris detail harga.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Label kiri, nilai kanan.
      children: [
        Text(
          label, // Label harga.
          style: TextStyle(
            fontSize: 13, // Ukuran teks.
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal, // Tebal untuk total.
          ),
        ),
        Text(
          value, // Nilai harga.
          style: TextStyle(
            fontSize: 13, // Ukuran teks.
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal, // Tebal untuk total.
          ),
        ),
      ],
    );
  }
}
