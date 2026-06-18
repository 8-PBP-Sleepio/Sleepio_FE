import 'dart:async'; // Mengimpor dependency yang dibutuhkan.
import 'package:flutter/material.dart'; // Mengimpor dependency yang dibutuhkan.
import 'package:intl/intl.dart'; // Mengimpor dependency yang dibutuhkan.

import 'payment_success_page.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../models/addon_model.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../theme/app_colors.dart'; // Mengimpor dependency yang dibutuhkan.

class QRISPaymentPage extends StatefulWidget { // Mendeklarasikan class.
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

  const QRISPaymentPage({ // Mendeklarasikan nilai atau constructor konstan.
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

  @override // Menimpa method bawaan Flutter.
  State<QRISPaymentPage> createState() => _QRISPaymentPageState(); // Penjelasan baris kode.
} // Menutup blok kode.

class _QRISPaymentPageState extends State<QRISPaymentPage> { // Mendeklarasikan class.
  int seconds = 10; // Penjelasan baris kode.

  Timer? timer; // Penjelasan baris kode.
  final NumberFormat _currency = NumberFormat.currency( // Menyimpan nilai final.
    locale: 'id_ID', // Penjelasan baris kode.
    symbol: 'Rp ', // Penjelasan baris kode.
    decimalDigits: 0, // Penjelasan baris kode.
  ); // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  void initState() { // Menjalankan aksi tanpa nilai balik.
    super.initState(); // Penjelasan baris kode.

    startTimer(); // Penjelasan baris kode.
  } // Menutup blok kode.

  void startTimer() { // Menjalankan aksi tanpa nilai balik.
    timer = Timer.periodic(const Duration(seconds: 1), (timer) { // Penjelasan baris kode.
      if (seconds == 0) { // Mengecek kondisi tertentu.
        timer.cancel(); // Penjelasan baris kode.

        Navigator.pushReplacement( // Mengatur navigasi halaman.
          context, // Penjelasan baris kode.

          MaterialPageRoute( // Penjelasan baris kode.
            builder: (_) => PaymentSuccessPage( // Penjelasan baris kode.
              bookingCode: widget.bookingCode, // Mengolah data booking.
              totalPrice: widget.totalPrice, // Penjelasan baris kode.
              roomPrice: widget.roomPrice, // Penjelasan baris kode.
              addonPrice: widget.addonPrice, // Penjelasan baris kode.
              adminFee: widget.adminFee, // Penjelasan baris kode.
              hotelName: widget.hotelName, // Penjelasan baris kode.
              hotelAddress: widget.hotelAddress, // Penjelasan baris kode.
              roomName: widget.roomName, // Penjelasan baris kode.
              nights: widget.nights, // Penjelasan baris kode.
              checkIn: widget.checkIn, // Penjelasan baris kode.
              checkOut: widget.checkOut, // Penjelasan baris kode.
              selectedAddons: widget.selectedAddons, // Penjelasan baris kode.
              paymentMethod: widget.paymentMethod, // Penjelasan baris kode.
            ), // Penjelasan baris kode.
          ), // Penjelasan baris kode.
        ); // Menutup blok kode.
      } else { // Penjelasan baris kode.
        setState(() { // Memperbarui state tampilan.
          seconds--; // Penjelasan baris kode.
        }); // Penjelasan baris kode.
      } // Menutup blok kode.
    }); // Penjelasan baris kode.
  } // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  Widget build(BuildContext context) { // Membuat widget tampilan.
    return Scaffold( // Mengembalikan nilai dari fungsi.
      backgroundColor: Colors.white, // Penjelasan baris kode.

      body: SafeArea( // Penjelasan baris kode.
        child: Padding( // Penjelasan baris kode.
          padding: const EdgeInsets.all(18), // Penjelasan baris kode.

          child: Column( // Penjelasan baris kode.
            crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.

            children: [ // Penjelasan baris kode.
              const SizedBox(height: 14), // Mendeklarasikan nilai atau constructor konstan.

              Center( // Penjelasan baris kode.
                child: Container( // Penjelasan baris kode.
                  padding: const EdgeInsets.symmetric( // Penjelasan baris kode.
                    horizontal: 14, // Penjelasan baris kode.
                    vertical: 8, // Penjelasan baris kode.
                  ), // Penjelasan baris kode.

                  decoration: BoxDecoration( // Penjelasan baris kode.
                    color: const Color(0xffFDE7E3), // Penjelasan baris kode.

                    borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.

                  child: Text( // Menampilkan teks pada UI.
                    "Complete within 00:${seconds.toString().padLeft(2, '0')}", // Penjelasan baris kode.

                    style: const TextStyle( // Penjelasan baris kode.
                      color: Colors.red, // Penjelasan baris kode.

                      fontWeight: FontWeight.bold, // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.

              const SizedBox(height: 12), // Mendeklarasikan nilai atau constructor konstan.

              const Center( // Mendeklarasikan nilai atau constructor konstan.
                child: Text( // Menampilkan teks pada UI.
                  "Payment time limit to secure your reservation.", // Penjelasan baris kode.

                  style: TextStyle(color: Colors.grey), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.

              const SizedBox(height: 20), // Mendeklarasikan nilai atau constructor konstan.

              Expanded( // Penjelasan baris kode.
                child: Container( // Penjelasan baris kode.
                  width: double.infinity, // Penjelasan baris kode.

                  padding: const EdgeInsets.all(14), // Penjelasan baris kode.

                  decoration: BoxDecoration( // Penjelasan baris kode.
                    color: Colors.white, // Penjelasan baris kode.

                    borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.

                    border: Border.all(color: Colors.grey.shade300), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.

                  child: Column( // Penjelasan baris kode.
                    children: [ // Penjelasan baris kode.
                      Container( // Penjelasan baris kode.
                        width: 176, // Penjelasan baris kode.
                        height: 176, // Penjelasan baris kode.

                        decoration: BoxDecoration( // Penjelasan baris kode.
                          color: Colors.grey.shade100, // Penjelasan baris kode.

                          borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                        ), // Penjelasan baris kode.

                        child: const Icon(Icons.qr_code_2, size: 140), // Menampilkan ikon pada UI.
                      ), // Penjelasan baris kode.

                      const SizedBox(height: 16), // Mendeklarasikan nilai atau constructor konstan.

                      Container( // Penjelasan baris kode.
                        width: double.infinity, // Penjelasan baris kode.

                        padding: const EdgeInsets.all(14), // Penjelasan baris kode.

                        decoration: BoxDecoration( // Penjelasan baris kode.
                          color: Colors.grey.shade100, // Penjelasan baris kode.

                          borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                        ), // Penjelasan baris kode.

                        child: Column( // Penjelasan baris kode.
                          children: [ // Penjelasan baris kode.
                            const Text("Total Payment"), // Mendeklarasikan nilai atau constructor konstan.

                            const SizedBox(height: 7), // Mendeklarasikan nilai atau constructor konstan.

                            Text( // Menampilkan teks pada UI.
                              _currency.format(widget.totalPrice), // Penjelasan baris kode.

                              style: const TextStyle( // Penjelasan baris kode.
                                fontSize: 16, // Penjelasan baris kode.

                                color: AppColors.primary, // Penjelasan baris kode.

                                fontWeight: FontWeight.bold, // Penjelasan baris kode.
                              ), // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ], // Menutup blok kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.

                      const Spacer(), // Mendeklarasikan nilai atau constructor konstan.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.
            ], // Menutup blok kode.
          ), // Penjelasan baris kode.
        ), // Penjelasan baris kode.
      ), // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  void dispose() { // Menjalankan aksi tanpa nilai balik.
    timer?.cancel(); // Penjelasan baris kode.
    super.dispose(); // Penjelasan baris kode.
  } // Menutup blok kode.
} // Menutup blok kode.

