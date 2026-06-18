import 'package:flutter/material.dart'; // Import widget dasar Flutter.

import '../models/room_type_model.dart'; // Import model tipe kamar.
import '../theme/app_colors.dart'; // Import warna tema aplikasi.

class RoomTypeCard extends StatelessWidget {
  // Widget kartu untuk menampilkan satu pilihan tipe kamar.
  const RoomTypeCard({
    super.key, // Key widget.
    required this.roomType, // Data tipe kamar.
    required this.isSelected, // Status apakah tipe kamar sedang dipilih.
    required this.onTap, // Aksi saat tipe kamar bisa dipilih.
    required this.guestTotal, // Jumlah tamu yang dipilih user.
    this.onUnavailableTap, // Aksi opsional saat tipe kamar tidak tersedia.
  });

  final RoomTypeModel roomType; // Data tipe kamar yang ditampilkan.
  final bool isSelected; // Penanda kartu terpilih.
  final VoidCallback onTap; // Callback untuk memilih tipe kamar.
  final int guestTotal; // Jumlah tamu untuk cek kapasitas.
  final VoidCallback? onUnavailableTap; // Callback jika kamar tidak tersedia.

  @override
  Widget build(BuildContext context) {
    // Membuat tampilan kartu tipe kamar.
    final hasEnoughCapacity = roomType.capacity >= guestTotal; // Cek kapasitas kamar.
    final hasStock = roomType.availableRooms > 0 && roomType.sampleRoomId != 0; // Cek stok kamar.
    final isAvailable = hasEnoughCapacity && hasStock; // Kamar tersedia jika kapasitas dan stok valid.
    final unavailableText = !hasEnoughCapacity
        ? "Max ${roomType.capacity} persons" // Pesan jika kapasitas kurang.
        : "Sold out"; // Pesan jika stok habis.

    return GestureDetector(
      onTap: isAvailable ? onTap : onUnavailableTap, // Pilih aksi sesuai status kamar.
      child: Container(
        margin: const EdgeInsets.only(bottom: 8), // Jarak bawah kartu.
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9), // Padding isi kartu.
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8), // Sudut kartu membulat.
          border: Border.all(
            color: isSelected && isAvailable
                ? AppColors.primary // Border biru saat dipilih.
                : Colors.grey.shade300, // Border abu-abu default.
          ),
          color: isSelected && isAvailable
              ? AppColors.secondary // Background saat dipilih.
              : !isAvailable
              ? Colors.grey.shade100 // Background saat tidak tersedia.
              : Colors.white, // Background normal.
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween, // Info kiri dan harga kanan.
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Info kamar rata kiri.
                children: [
                  Text(
                    roomType.name, // Nama tipe kamar.
                    style: TextStyle(
                      fontWeight: FontWeight.bold, // Nama kamar tebal.
                      fontSize: 14, // Ukuran nama kamar.
                      color: !isAvailable ? Colors.grey : Colors.black, // Abu-abu jika tidak tersedia.
                    ),
                  ),
                  const SizedBox(height: 4), // Spasi bawah nama kamar.
                  Text(
                    roomType.description, // Deskripsi tipe kamar.
                    maxLines: 2, // Maksimal dua baris.
                    overflow: TextOverflow.ellipsis, // Potong teks jika terlalu panjang.
                    style: TextStyle(
                      color: !isAvailable ? Colors.grey.shade500 : Colors.black54, // Warna deskripsi.
                      fontSize: 12, // Ukuran deskripsi.
                      height: 1.35, // Jarak antar baris deskripsi.
                    ),
                  ),
                  const SizedBox(height: 4), // Spasi sebelum kapasitas.
                  Row(
                    children: [
                      Icon(
                        Icons.people_outline, // Ikon kapasitas tamu.
                        size: 12, // Ukuran ikon kapasitas.
                        color: hasEnoughCapacity ? Colors.green : Colors.red, // Warna sesuai kapasitas.
                      ),
                      const SizedBox(width: 4), // Spasi ikon dan teks kapasitas.
                      Text(
                        hasEnoughCapacity
                            ? "Max ${roomType.capacity} persons" // Kapasitas maksimal.
                            : unavailableText, // Pesan tidak tersedia.
                        style: TextStyle(
                          fontSize: 11, // Ukuran teks kapasitas.
                          color: hasEnoughCapacity ? Colors.green : Colors.red, // Warna teks kapasitas.
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12), // Spasi antara info kiri dan harga kanan.
            Align(
              alignment: Alignment.centerRight, // Blok harga tetap berada di kanan.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, // Isi blok harga rata kiri.
                children: [
                  Text(
                    roomType.priceRange, // Rentang harga kamar.
                    style: TextStyle(
                      color: !isAvailable ? Colors.grey : AppColors.primary, // Warna harga sesuai status.
                      fontWeight: FontWeight.bold, // Harga dibuat tebal.
                      fontSize: 15, // Ukuran harga.
                    ),
                  ),
                  const Text("/ Night", style: TextStyle(fontSize: 12)), // Label harga per malam.
                  Container(
                    margin: const EdgeInsets.only(top: 4), // Jarak atas label stok.
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), // Padding label stok.
                    decoration: BoxDecoration(
                      color: isAvailable ? Colors.green.shade100 : Colors.red.shade50, // Warna label stok.
                      borderRadius: BorderRadius.circular(4), // Sudut label stok.
                    ),
                    child: Text(
                      isAvailable ? "${roomType.availableRooms} left" : unavailableText, // Stok atau status.
                      style: TextStyle(
                        color: isAvailable ? Colors.green.shade700 : Colors.red.shade600, // Warna teks stok.
                        fontSize: 10, // Ukuran teks stok.
                        fontWeight: FontWeight.w700, // Teks stok tebal.
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
