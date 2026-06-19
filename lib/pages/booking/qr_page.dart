import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/addon_model.dart';
import '../../client/api_config.dart';
import '../../services/auth_service.dart';
import '../../services/receipt_pdf_service.dart';
import '../../theme/app_colors.dart';
import 'receipt_pdf_preview_page.dart';

class QrPage extends StatelessWidget {
  final String bookingCode; // Kode booking yang diubah menjadi QR.
  final String hotelName; // Nama hotel yang ditampilkan di kartu QR.
  final String hotelAddress; // Alamat hotel untuk receipt PDF.
  final String roomName; // Nama kamar yang dipesan.
  final int nights; // Lama menginap untuk receipt.
  final int roomPrice; // Harga kamar untuk receipt.
  final int addonPrice; // Harga add-on untuk receipt.
  final int adminFee; // Admin fee yang sudah dibayar.
  final int totalPrice; // Total pembayaran akhir.
  final DateTime checkIn; // Tanggal check-in booking.
  final DateTime checkOut; // Tanggal check-out booking.
  final List<AddonModel> selectedAddons; // Add-on yang ikut masuk receipt.
  final String paymentMethod; // Metode pembayaran yang dipakai.
  final String? guestName; // Nama tamu opsional jika dikirim dari halaman sebelumnya.
  final String? pdfReceipt; // Path atau URL PDF receipt dari backend jika tersedia.

  const QrPage({
    super.key,
    required this.bookingCode,
    required this.hotelName,
    required this.hotelAddress,
    required this.roomName,
    required this.nights,
    required this.roomPrice,
    required this.addonPrice,
    required this.adminFee,
    required this.totalPrice,
    required this.checkIn,
    required this.checkOut,
    required this.selectedAddons,
    required this.paymentMethod,
    this.guestName,
    this.pdfReceipt,
  });

  // Data receipt dibentuk dari data booking dan data user yang sedang login.
  ReceiptPdfData get _receiptData => ReceiptPdfData(
    bookingCode: bookingCode,
    hotelName: hotelName,
    hotelAddress: hotelAddress,
    roomName: roomName,
    nights: nights,
    roomPrice: roomPrice,
    adminFee: adminFee,
    addonPrice: addonPrice,
    totalPrice: totalPrice,
    checkIn: checkIn,
    checkOut: checkOut,
    selectedAddons: selectedAddons,
    guestName: _guestName,
    guestEmail: _userValue(const ['email'], '-'),
    guestPhone: _userValue(const ['phone', 'phone_number', 'no_hp'], '-'),
    paymentMethod: paymentMethod,
  );

  // Jika nama tamu tidak dikirim lewat parameter, ambil dari session user.
  String get _guestName =>
      guestName ?? _userValue(const ['name', 'username'], '-');

  // URL ini yang dimasukkan ke QR, supaya saat discan membuka halaman receipt publik dari backend.
  String get _receiptUrl {
    final receiptPath = pdfReceipt?.trim() ?? '';
    if (receiptPath.startsWith('http')) return receiptPath;

    final encodedBookingCode = Uri.encodeComponent(bookingCode);
    return ApiConfig.uri('receipts/$encodedBookingCode').toString();
  }

  // Membaca satu nilai profil dari beberapa kemungkinan nama field API.
  String _userValue(List<String> keys, String fallback) {
    final user = AuthService.currentSession?.user;
    if (user == null) return fallback;

    for (final key in keys) {
      final value = user[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }

    return fallback;
  }

  // Membuka receipt PDF dari QR page agar user bisa mencetak atau membagikan bukti booking.
  void _openReceiptPreview(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReceiptPdfPreviewPage(receiptData: _receiptData),
      ),
    );
  }

  // Menyusun tampilan QR booking dan tombol preview receipt.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),

      appBar: AppBar(
        title: const Text(
          "QR Booking",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),

        centerTitle: true,

        backgroundColor: Colors.white,

        elevation: 0,
      ),

      body: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          children: [
            const SizedBox(height: 14),

            // QR CARD
            Container(
              width: double.infinity,

              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(8),

                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    color: Colors.black.withValues(alpha: 0.05),
                  ),
                ],
              ),

              child: Column(
                children: [
                  // QR
                  QrImageView( // QR BERISI URL RECEIPT BERDASARKAN BOOKING CODE
                    data: _receiptUrl,
                    version: QrVersions.auto,
                    size: 176,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    bookingCode,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Divider(color: Colors.grey.shade300),

                  const SizedBox(height: 14),

                  // DETAIL
                  Align(
                    alignment: Alignment.centerLeft,

                    child: Text(
                      _guestName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff1E2A5A),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Align(
                    alignment: Alignment.centerLeft,

                    child: Text(
                      hotelName,
                      style: TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Align(
                    alignment: Alignment.centerLeft,

                    child: Text(
                      "${checkIn.day}/${checkIn.month}/${checkIn.year} - ${checkOut.day}/${checkOut.month}/${checkOut.year}",
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // BUTTON
            SizedBox(
              width: double.infinity,
              height: 48,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),

                  elevation: 4,
                ),

                onPressed: () => _openReceiptPreview(context),

                child: const Text(
                  "Preview PDF",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}

