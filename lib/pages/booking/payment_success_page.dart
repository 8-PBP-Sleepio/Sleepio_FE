// Halaman ini ditampilkan setelah pembayaran booking berhasil.
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/addon_model.dart';
import '../../services/auth_service.dart';
import '../../services/receipt_pdf_service.dart';
import '../../theme/app_colors.dart';
import '../home_page.dart';
import 'qr_page.dart';
import 'receipt_pdf_preview_page.dart';

class PaymentSuccessPage extends StatelessWidget {
  final String
  bookingCode; // Kode booking yang ditampilkan di halaman sukses dan receipt.
  final int totalPrice; // Total akhir yang sudah dibayar user.
  final int roomPrice; // Komponen harga kamar untuk detail receipt.
  final int addonPrice; // Komponen harga add-on untuk detail receipt.
  final int adminFee; // Biaya admin yang ditambahkan saat checkout.

  final String hotelName; // Nama hotel untuk receipt dan detail booking.
  final String hotelAddress; // Alamat hotel untuk receipt.
  final String roomName; // Nama kamar yang berhasil dipesan.
  final int nights; // Lama menginap yang dicetak di receipt.
  final DateTime checkIn; // Tanggal check-in booking berhasil.
  final DateTime checkOut; // Tanggal check-out booking berhasil.
  final String? pdfReceipt; // Path PDF receipt backend yang akan dimasukkan ke QR.
  final List<AddonModel>
  selectedAddons; // Add-on yang ikut dibayar dan dicetak.
  final String paymentMethod; // Metode pembayaran yang dipakai user.

  const PaymentSuccessPage({
    super.key,
    required this.bookingCode,
    required this.totalPrice,
    required this.roomPrice,
    required this.addonPrice,
    required this.adminFee,
    required this.hotelName,
    required this.hotelAddress,
    required this.roomName,
    required this.nights,
    required this.checkIn,
    required this.checkOut,
    this.pdfReceipt,
    required this.selectedAddons,
    required this.paymentMethod,
  });

  // Menggabungkan data booking dan data user menjadi struktur receipt PDF.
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
    guestName: _userValue(const ['name', 'username'], '-'),
    guestEmail: _userValue(const ['email'], '-'),
    guestPhone: _userValue(const ['phone', 'phone_number', 'no_hp'], '-'),
    paymentMethod: paymentMethod,
  );

  // Membaca data user dari session dengan beberapa kemungkinan nama field dari API.
  String _userValue(List<String> keys, String fallback) {
    final user = AuthService.currentSession?.user;
    if (user == null) return fallback;

    for (final key in keys) {
      final value = user[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }

    return fallback;
  }

  // Membuka halaman preview PDF tanpa mengubah status booking.
  void _openReceiptPreview(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReceiptPdfPreviewPage(receiptData: _receiptData),
      ),
    );
  }

  // Mengembalikan user ke tab My Booking setelah alur pembayaran selesai.
  void _goToMyBooking(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage(initialIndex: 1)),
      (route) => false,
    );
  }

  // Menyusun tampilan sukses pembayaran booking beserta akses QR dan receipt.
  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),

      appBar: AppBar(
        title: const Text(
          "Payment Success",
          style: TextStyle(color: Colors.black),
        ),

        centerTitle: true,

        backgroundColor: Colors.white,

        elevation: 0,
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              const Icon(Icons.check_circle, size: 72, color: Colors.green),

              const SizedBox(height: 14),

              const Text(
                "Payment Completed",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text("Booking Code: $bookingCode"),

              const SizedBox(height: 4),

              Text("Total: ${currency.format(totalPrice)}"),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 44,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),

                  onPressed: () {
                    Navigator.push(
                      context,

                      MaterialPageRoute(
                        builder: (_) => QrPage(
                          bookingCode: bookingCode,
                          hotelName: hotelName,
                          hotelAddress: hotelAddress,
                          roomName: roomName,
                          nights: nights,
                          roomPrice: roomPrice,
                          addonPrice: addonPrice,
                          adminFee: adminFee,
                          totalPrice: totalPrice,
                          checkIn: checkIn,
                          checkOut: checkOut,
                          pdfReceipt: pdfReceipt,
                          selectedAddons: selectedAddons,
                          paymentMethod: paymentMethod,
                        ),
                      ),
                    );
                  },

                  child: const Text(
                    "Show QR Code",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 44,

                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),

                  onPressed: () => _openReceiptPreview(context),

                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),

                  label: const Text(
                    "Preview PDF Receipt",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 44,
                child: TextButton(
                  onPressed: () => _goToMyBooking(context),
                  child: const Text(
                    "Back to My Booking",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
