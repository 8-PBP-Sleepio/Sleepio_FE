// Halaman ini ditampilkan setelah pembayaran booking berhasil.
import 'package:flutter/material.dart'; // Mengimpor dependency yang dibutuhkan.
import 'package:intl/intl.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../models/addon_model.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../services/auth_service.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../services/receipt_pdf_service.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../theme/app_colors.dart'; // Mengimpor dependency yang dibutuhkan.
import '../home_page.dart'; // Mengimpor dependency yang dibutuhkan.
import 'qr_page.dart'; // Mengimpor dependency yang dibutuhkan.
import 'receipt_pdf_preview_page.dart'; // Mengimpor dependency yang dibutuhkan.

class PaymentSuccessPage extends StatelessWidget { // Mendeklarasikan class.
  final String bookingCode; // Menyimpan nilai final.
  final int totalPrice; // Menyimpan nilai final.
  final int roomPrice; // Menyimpan nilai final.
  final int addonPrice; // Menyimpan nilai final.
  final int adminFee; // Menyimpan nilai final.

  final String hotelName; // Menyimpan nilai final.
  final String hotelAddress; // Menyimpan nilai final.
  final String roomName; // Menyimpan nilai final.
  final int nights; // Menyimpan nilai final.
  final DateTime checkIn; // Menyimpan nilai final.
  final DateTime checkOut; // Menyimpan nilai final.
  final List<AddonModel> selectedAddons; // Menyimpan nilai final.
  final String paymentMethod; // Menyimpan nilai final.

  const PaymentSuccessPage({ // Mendeklarasikan nilai atau constructor konstan.
    super.key, // Penjelasan baris kode.
    required this.bookingCode, // Mengolah data booking.
    required this.totalPrice, // Penjelasan baris kode.
    required this.roomPrice, // Penjelasan baris kode.
    required this.addonPrice, // Penjelasan baris kode.
    required this.adminFee, // Penjelasan baris kode.
    required this.hotelName, // Penjelasan baris kode.
    required this.hotelAddress, // Penjelasan baris kode.
    required this.roomName, // Penjelasan baris kode.
    required this.nights, // Penjelasan baris kode.
    required this.checkIn, // Penjelasan baris kode.
    required this.checkOut, // Penjelasan baris kode.
    required this.selectedAddons, // Penjelasan baris kode.
    required this.paymentMethod, // Penjelasan baris kode.
  }); // Penjelasan baris kode.

  ReceiptPdfData get _receiptData => ReceiptPdfData( // Penjelasan baris kode.
    bookingCode: bookingCode, // Mengolah data booking.
    hotelName: hotelName, // Penjelasan baris kode.
    hotelAddress: hotelAddress, // Penjelasan baris kode.
    roomName: roomName, // Penjelasan baris kode.
    nights: nights, // Penjelasan baris kode.
    roomPrice: roomPrice, // Penjelasan baris kode.
    adminFee: adminFee, // Penjelasan baris kode.
    addonPrice: addonPrice, // Penjelasan baris kode.
    totalPrice: totalPrice, // Penjelasan baris kode.
    checkIn: checkIn, // Penjelasan baris kode.
    checkOut: checkOut, // Penjelasan baris kode.
    selectedAddons: selectedAddons, // Penjelasan baris kode.
    guestName: _userValue(const ['name', 'username'], '-'), // Penjelasan baris kode.
    guestEmail: _userValue(const ['email'], '-'), // Penjelasan baris kode.
    guestPhone: _userValue(const ['phone', 'phone_number', 'no_hp'], '-'), // Penjelasan baris kode.
    paymentMethod: paymentMethod, // Penjelasan baris kode.
  ); // Menutup blok kode.

  String _userValue(List<String> keys, String fallback) { // Penjelasan baris kode.
    final user = AuthService.currentSession?.user; // Menyimpan nilai final.
    if (user == null) return fallback; // Mengecek kondisi tertentu.

    for (final key in keys) { // Melakukan perulangan data.
      final value = user[key]?.toString().trim(); // Menyimpan nilai final.
      if (value != null && value.isNotEmpty) return value; // Mengecek kondisi tertentu.
    } // Menutup blok kode.

    return fallback; // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  void _openReceiptPreview(BuildContext context) { // Menjalankan aksi tanpa nilai balik.
    Navigator.push( // Mengatur navigasi halaman.
      context, // Penjelasan baris kode.
      MaterialPageRoute( // Penjelasan baris kode.
        builder: (_) => ReceiptPdfPreviewPage(receiptData: _receiptData), // Penjelasan baris kode.
      ), // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  void _goToMyBooking(BuildContext context) { // Menjalankan aksi tanpa nilai balik.
    Navigator.pushAndRemoveUntil( // Mengatur navigasi halaman.
      context, // Penjelasan baris kode.
      MaterialPageRoute(builder: (_) => const HomePage(initialIndex: 1)), // Penjelasan baris kode.
      (route) => false, // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  Widget build(BuildContext context) { // Membuat widget tampilan.
    final currency = NumberFormat.currency( // Menyimpan nilai final.
      locale: 'id_ID', // Penjelasan baris kode.
      symbol: 'Rp ', // Penjelasan baris kode.
      decimalDigits: 0, // Penjelasan baris kode.
    ); // Menutup blok kode.

    return Scaffold( // Mengembalikan nilai dari fungsi.
      backgroundColor: const Color(0xffF7F7F7), // Penjelasan baris kode.

      appBar: AppBar( // Penjelasan baris kode.
        title: const Text( // Menampilkan teks pada UI.
          "Payment Success", // Penjelasan baris kode.
          style: TextStyle(color: Colors.black), // Penjelasan baris kode.
        ), // Penjelasan baris kode.

        centerTitle: true, // Penjelasan baris kode.

        backgroundColor: Colors.white, // Penjelasan baris kode.

        elevation: 0, // Penjelasan baris kode.
      ), // Penjelasan baris kode.

      body: Center( // Penjelasan baris kode.
        child: Padding( // Penjelasan baris kode.
          padding: const EdgeInsets.all(18), // Penjelasan baris kode.

          child: Column( // Penjelasan baris kode.
            mainAxisAlignment: MainAxisAlignment.center, // Penjelasan baris kode.

            children: [ // Penjelasan baris kode.
              const Icon(Icons.check_circle, size: 72, color: Colors.green), // Mendeklarasikan nilai atau constructor konstan.

              const SizedBox(height: 14), // Mendeklarasikan nilai atau constructor konstan.

              const Text( // Mendeklarasikan nilai atau constructor konstan.
                "Payment Completed", // Penjelasan baris kode.
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), // Penjelasan baris kode.
              ), // Penjelasan baris kode.

              const SizedBox(height: 8), // Mendeklarasikan nilai atau constructor konstan.

              Text("Booking Code: $bookingCode"), // Menampilkan teks pada UI.

              const SizedBox(height: 4), // Mendeklarasikan nilai atau constructor konstan.

              Text("Total: ${currency.format(totalPrice)}"), // Menampilkan teks pada UI.

              const SizedBox(height: 20), // Mendeklarasikan nilai atau constructor konstan.

              SizedBox( // Penjelasan baris kode.
                width: double.infinity, // Penjelasan baris kode.
                height: 44, // Penjelasan baris kode.

                child: ElevatedButton( // Penjelasan baris kode.
                  style: ElevatedButton.styleFrom( // Penjelasan baris kode.
                    backgroundColor: AppColors.primary, // Penjelasan baris kode.

                    shape: RoundedRectangleBorder( // Penjelasan baris kode.
                      borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.

                  onPressed: () { // Penjelasan baris kode.
                    Navigator.push( // Mengatur navigasi halaman.
                      context, // Penjelasan baris kode.

                      MaterialPageRoute( // Penjelasan baris kode.
                        builder: (_) => QrPage( // Penjelasan baris kode.
                          bookingCode: bookingCode, // Mengolah data booking.
                          hotelName: hotelName, // Penjelasan baris kode.
                          hotelAddress: hotelAddress, // Penjelasan baris kode.
                          roomName: roomName, // Penjelasan baris kode.
                          nights: nights, // Penjelasan baris kode.
                          roomPrice: roomPrice, // Penjelasan baris kode.
                          addonPrice: addonPrice, // Penjelasan baris kode.
                          adminFee: adminFee, // Penjelasan baris kode.
                          totalPrice: totalPrice, // Penjelasan baris kode.
                          checkIn: checkIn, // Penjelasan baris kode.
                          checkOut: checkOut, // Penjelasan baris kode.
                          selectedAddons: selectedAddons, // Penjelasan baris kode.
                          paymentMethod: paymentMethod, // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ); // Menutup blok kode.
                  }, // Menutup blok kode.

                  child: const Text( // Menampilkan teks pada UI.
                    "Show QR Code", // Penjelasan baris kode.
                    style: TextStyle( // Penjelasan baris kode.
                      color: Colors.white, // Penjelasan baris kode.
                      fontWeight: FontWeight.bold, // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.

              const SizedBox(height: 12), // Mendeklarasikan nilai atau constructor konstan.

              SizedBox( // Penjelasan baris kode.
                width: double.infinity, // Penjelasan baris kode.
                height: 44, // Penjelasan baris kode.

                child: OutlinedButton.icon( // Menampilkan ikon pada UI.
                  style: OutlinedButton.styleFrom( // Penjelasan baris kode.
                    foregroundColor: AppColors.primary, // Penjelasan baris kode.
                    side: const BorderSide(color: AppColors.primary), // Penjelasan baris kode.
                    shape: RoundedRectangleBorder( // Penjelasan baris kode.
                      borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.

                  onPressed: () => _openReceiptPreview(context), // Penjelasan baris kode.

                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18), // Menampilkan ikon pada UI.

                  label: const Text( // Menampilkan teks pada UI.
                    "Preview PDF Receipt", // Penjelasan baris kode.
                    style: TextStyle(fontWeight: FontWeight.bold), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.

              const SizedBox(height: 12), // Mendeklarasikan nilai atau constructor konstan.

              SizedBox( // Penjelasan baris kode.
                width: double.infinity, // Penjelasan baris kode.
                height: 44, // Penjelasan baris kode.
                child: TextButton( // Penjelasan baris kode.
                  onPressed: () => _goToMyBooking(context), // Mengolah data booking.
                  child: const Text( // Menampilkan teks pada UI.
                    "Back to My Booking", // Mengolah data booking.
                    style: TextStyle(fontWeight: FontWeight.bold), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.
            ], // Menutup blok kode.
          ), // Penjelasan baris kode.
        ), // Penjelasan baris kode.
      ), // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.
} // Menutup blok kode.

