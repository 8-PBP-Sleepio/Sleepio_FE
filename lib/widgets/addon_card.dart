import 'package:flutter/material.dart'; // Import komponen UI Flutter.
import 'package:intl/intl.dart'; // Import formatter harga.

import '../models/addon_model.dart'; // Model add-on.
import '../theme/app_colors.dart'; // Warna tema aplikasi.

// Widget ini menampilkan satu add-on beserta tombol tambah dan kurang.
class AddonCard extends StatelessWidget {
  final AddonModel addon; // Data add-on yang ditampilkan.
  final VoidCallback onAdd; // Aksi saat tombol plus ditekan.
  final VoidCallback onRemove; // Aksi saat tombol minus ditekan.

  const AddonCard({
    super.key, // Key widget.
    required this.addon, // Menerima data add-on.
    required this.onAdd, // Menerima callback tambah.
    required this.onRemove, // Menerima callback kurang.
  });

  IconData get _icon {
    // Menentukan ikon berdasarkan nama add-on.
    final title = addon.title.toLowerCase(); // Ubah title ke lowercase untuk pencarian.

    if (title.contains('breakfast')) {
      return Icons.restaurant; // Ikon untuk breakfast.
    }
    if (title.contains('airport') || title.contains('pickup')) {
      return Icons.flight_takeoff; // Ikon untuk airport pickup.
    }
    if (title.contains('extra bed')) {
      return Icons.bed; // Ikon untuk extra bed.
    }
    if (title.contains('late checkout')) {
      return Icons.timer_outlined; // Ikon untuk late checkout.
    }
    if (title.contains('romantic')) {
      return Icons.favorite_border; // Ikon untuk romantic setup.
    }
    if (title.contains('laundry')) {
      return Icons.local_laundry_service; // Ikon untuk laundry.
    }
    if (title.contains('massage')) {
      return Icons.spa_outlined; // Ikon untuk massage.
    }

    return Icons.add_circle_outline; // Ikon default add-on.
  }

  String _priceLabel(NumberFormat currency) {
    // Membuat label harga sesuai jenis add-on.
    final title = addon.title.toLowerCase(); // Ubah title ke lowercase.
    final price = currency.format(addon.price); // Format harga menjadi Rupiah.

    if (title.contains('breakfast')) {
      return '$price / person'; // Harga breakfast per orang.
    }
    if (title.contains('airport') || title.contains('pickup')) {
      return '$price / car'; // Harga pickup per mobil.
    }
    if (title.contains('extra bed')) {
      return '$price / night'; // Harga extra bed per malam.
    }
    if (title.contains('late checkout')) {
      return '$price (until 4 PM)'; // Label khusus late checkout.
    }
    if (title.contains('romantic')) {
      return '$price / room'; // Harga romantic setup per kamar.
    }
    if (title.contains('laundry')) {
      return '$price / kg'; // Harga laundry per kilogram.
    }

    return price; // Label harga default.
  }

  @override
  Widget build(BuildContext context) {
    // Membuat tampilan kartu add-on.
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ); // Formatter Rupiah.

    return Container(
      margin: const EdgeInsets.only(bottom: 8), // Jarak bawah kartu.
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), // Padding isi kartu.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8), // Sudut kartu membulat.
        border: Border.all(color: Colors.grey.shade300), // Border kartu.
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pisahkan info dan kontrol qty.
        children: [
          SizedBox(
            width: 34, // Lebar area ikon.
            child: Icon(_icon, color: AppColors.primary, size: 22), // Ikon add-on.
          ),
          const SizedBox(width: 8), // Spasi setelah ikon.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, // Ratakan teks ke kiri.
              children: [
                Text(
                  addon.title, // Nama add-on.
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ), // Style nama add-on.
                ),
                const SizedBox(height: 4), // Spasi antara nama dan harga.
                Text(
                  _priceLabel(currency), // Harga add-on.
                  style: const TextStyle(color: Colors.grey, fontSize: 11), // Style harga.
                ),
              ],
            ),
          ),
          const SizedBox(width: 8), // Spasi sebelum kontrol qty.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), // Padding kontrol qty.
            decoration: BoxDecoration(
              color: Colors.grey.shade100, // Background kontrol qty.
              borderRadius: BorderRadius.circular(8), // Sudut kontrol qty.
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onRemove, // Kurangi qty saat ditekan.
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ), // Tampilan tombol minus.
                    child: const Icon(Icons.remove, size: 14), // Ikon minus.
                  ),
                ),
                SizedBox(
                  width: 26, // Lebar area qty.
                  child: Center(
                    child: Text(
                      "${addon.qty}", // Jumlah add-on yang dipilih.
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ), // Style angka qty.
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: onAdd, // Tambah qty saat ditekan.
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ), // Tampilan tombol plus.
                    child: const Icon(Icons.add, color: Colors.white, size: 14), // Ikon plus.
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
