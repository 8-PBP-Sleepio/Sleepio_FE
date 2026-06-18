import 'package:flutter/material.dart'; // Import komponen UI Flutter.
import 'package:intl/intl.dart'; // Import formatter tanggal.

import '../theme/app_colors.dart'; // Import warna tema aplikasi.

class DatePickerCard extends StatelessWidget {
  // Widget kartu untuk menampilkan tanggal check-in dan check-out.
  final DateTime checkIn; // Tanggal check-in yang sedang dipilih.
  final DateTime checkOut; // Tanggal check-out yang sedang dipilih.
  final VoidCallback onTap; // Aksi saat kartu ditekan.

  const DatePickerCard({
    super.key, // Key opsional untuk identitas widget di tree Flutter.
    required this.checkIn, // Tanggal awal yang akan ditampilkan di kartu.
    required this.checkOut, // Tanggal akhir yang akan ditampilkan di kartu.
    required this.onTap, // Callback untuk membuka dialog pemilihan tanggal.
  });

  String _formatDate(DateTime date) {
    // Helper untuk mengubah DateTime menjadi teks tanggal.
    return DateFormat('dd MMM yyyy').format(date); // Format contoh: 18 Jun 2026.
  }

  @override
  Widget build(BuildContext context) {
    // Membuat tampilan kartu date picker.
    return InkWell(
      onTap: onTap, // Jalankan aksi untuk membuka date picker.
      child: Container(
        padding: const EdgeInsets.all(12), // Jarak isi kartu.
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8), // Sudut kartu membulat.
          border: Border.all(color: Colors.grey.shade300), // Border kartu.
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Pisahkan ikon, teks, dan panah.
          children: [
            const Icon(Icons.date_range, color: AppColors.primary, size: 18), // Ikon kalender.
            const SizedBox(width: 9), // Spasi antara ikon dan teks.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Teks rata kiri.
                children: [
                  const Text(
                    "Check-in / Check-out", // Label kartu tanggal.
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13), // Style label.
                  ),
                  const SizedBox(height: 4), // Spasi antara label dan tanggal.
                  Text(
                    "${_formatDate(checkIn)} -> ${_formatDate(checkOut)}", // Rentang tanggal yang dipilih.
                    style: const TextStyle(fontSize: 12), // Style teks tanggal.
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18), // Ikon panah untuk menandai bisa ditekan.
          ],
        ),
      ),
    );
  }
}
