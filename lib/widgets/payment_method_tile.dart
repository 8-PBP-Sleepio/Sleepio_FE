import 'package:flutter/material.dart'; // Import komponen UI Flutter.
import '../theme/app_colors.dart'; // Import warna tema aplikasi.

// Widget ini menampilkan satu pilihan metode pembayaran.
class PaymentMethodTile extends StatelessWidget {
  final String title; // Nama metode pembayaran.
  final bool isSelected; // Menandai apakah metode ini sedang dipilih.
  final VoidCallback onTap; // Aksi saat tile ditekan.

  const PaymentMethodTile({
    super.key, // Key opsional untuk identitas widget di tree Flutter.
    required this.title, // Nama metode pembayaran yang tampil di tile.
    required this.isSelected, // Status untuk membedakan tile aktif dan tidak aktif.
    required this.onTap, // Callback untuk memilih metode pembayaran ini.
  });

  @override
  Widget build(BuildContext context) {
    // Membuat tampilan tile metode pembayaran.
    return GestureDetector(
      onTap: onTap, // Jalankan callback saat ditekan.
      child: Container(
        margin: const EdgeInsets.only(bottom: 8), // Jarak bawah antar tile.
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11), // Jarak isi tile.
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondary : Colors.grey.shade100, // Warna berubah saat dipilih.
          borderRadius: BorderRadius.circular(8), // Sudut tile membulat.
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent, // Border aktif jika dipilih.
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.account_balance, // Ikon metode pembayaran bank.
              size: 18, // Ukuran ikon.
              color: isSelected ? AppColors.primary : Colors.grey, // Warna ikon mengikuti status.
            ),
            const SizedBox(width: 9), // Spasi antara ikon dan teks.
            Text(
              title, // Tampilkan nama metode pembayaran.
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13), // Style teks metode.
            ),
          ],
        ),
      ),
    );
  }
}
