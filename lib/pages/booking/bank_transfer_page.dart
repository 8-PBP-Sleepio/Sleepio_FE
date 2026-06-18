import 'dart:async'; // Mengimpor dependency yang dibutuhkan.
import 'package:flutter/material.dart'; // Mengimpor dependency yang dibutuhkan.
import 'package:intl/intl.dart'; // Mengimpor dependency yang dibutuhkan.

import 'payment_success_page.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../models/addon_model.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../theme/app_colors.dart'; // Mengimpor dependency yang dibutuhkan.

class BankTransferPage extends StatefulWidget { // Mendeklarasikan class.
  final String bookingCode; // Menyimpan nilai final.
  final int totalPrice; // Menyimpan nilai final.
  final int roomPrice; // Menyimpan nilai final.
  final int addonPrice; // Menyimpan nilai final.
  final int adminFee; // Menyimpan nilai final.
  final int nights; // Menyimpan nilai final.
  final String roomName; // Menyimpan nilai final.
  final String hotelName; // Menyimpan nilai final.
  final String hotelAddress; // Menyimpan nilai final.
  final DateTime checkIn; // Menyimpan nilai final.
  final DateTime checkOut; // Menyimpan nilai final.
  final List<AddonModel> selectedAddons; // Menyimpan nilai final.
  final String paymentMethod; // Menyimpan nilai final.

  const BankTransferPage({ // Mendeklarasikan nilai atau constructor konstan.
    super.key, // Penjelasan baris kode.
    required this.bookingCode, // Mengolah data booking.
    required this.totalPrice, // Penjelasan baris kode.
    required this.roomPrice, // Penjelasan baris kode.
    required this.addonPrice, // Penjelasan baris kode.
    required this.adminFee, // Penjelasan baris kode.
    required this.nights, // Penjelasan baris kode.
    required this.roomName, // Penjelasan baris kode.
    required this.hotelName, // Penjelasan baris kode.
    required this.hotelAddress, // Penjelasan baris kode.
    required this.checkIn, // Penjelasan baris kode.
    required this.checkOut, // Penjelasan baris kode.
    required this.selectedAddons, // Penjelasan baris kode.
    required this.paymentMethod, // Penjelasan baris kode.
  }); // Penjelasan baris kode.

  @override // Menimpa method bawaan Flutter.
  State<BankTransferPage> createState() => _BankTransferPageState(); // Penjelasan baris kode.
} // Menutup blok kode.

class _BankTransferPageState extends State<BankTransferPage> { // Mendeklarasikan class.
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
  void dispose() { // Menjalankan aksi tanpa nilai balik.
    timer?.cancel(); // Penjelasan baris kode.
    super.dispose(); // Penjelasan baris kode.
  } // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  Widget build(BuildContext context) { // Membuat widget tampilan.
    return Scaffold( // Mengembalikan nilai dari fungsi.
      backgroundColor: const Color(0xffFAFAFA), // Penjelasan baris kode.
      body: SafeArea( // Penjelasan baris kode.
        child: SingleChildScrollView( // Penjelasan baris kode.
          padding: const EdgeInsets.all(18), // Penjelasan baris kode.
          child: Column( // Penjelasan baris kode.
            children: [ // Penjelasan baris kode.
              const SizedBox(height: 14), // Mendeklarasikan nilai atau constructor konstan.

              // STATUS
              Container( // Penjelasan baris kode.
                padding: const EdgeInsets.symmetric( // Penjelasan baris kode.
                  horizontal: 14, // Penjelasan baris kode.
                  vertical: 8, // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                decoration: BoxDecoration( // Penjelasan baris kode.
                  color: const Color(0xffF5E2D2), // Penjelasan baris kode.
                  borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                child: const Row( // Penjelasan baris kode.
                  mainAxisSize: MainAxisSize.min, // Penjelasan baris kode.
                  children: [ // Penjelasan baris kode.
                    Icon(Icons.access_time, size: 16, color: Color(0xff3B2414)), // Menampilkan ikon pada UI.
                    SizedBox(width: 6), // Penjelasan baris kode.
                    Text( // Menampilkan teks pada UI.
                      "AWAITING PAYMENT", // Penjelasan baris kode.
                      style: TextStyle( // Penjelasan baris kode.
                        fontWeight: FontWeight.bold, // Penjelasan baris kode.
                        color: Color(0xff3B2414), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ], // Menutup blok kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.

              const SizedBox(height: 18), // Mendeklarasikan nilai atau constructor konstan.

              const Text( // Mendeklarasikan nilai atau constructor konstan.
                "Payment deadline expires in", // Penjelasan baris kode.
                style: TextStyle(color: Colors.grey, fontSize: 13), // Penjelasan baris kode.
              ), // Penjelasan baris kode.
              const SizedBox(height: 8), // Mendeklarasikan nilai atau constructor konstan.
              Text( // Menampilkan teks pada UI.
                "00:${seconds.toString().padLeft(2, '0')}", // Penjelasan baris kode.
                style: const TextStyle( // Penjelasan baris kode.
                  fontSize: 28, // Penjelasan baris kode.
                  fontWeight: FontWeight.bold, // Penjelasan baris kode.
                  color: AppColors.primary, // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.
              const SizedBox(height: 26), // Mendeklarasikan nilai atau constructor konstan.

              Container( // Penjelasan baris kode.
                width: double.infinity, // Penjelasan baris kode.
                padding: const EdgeInsets.all(14), // Penjelasan baris kode.
                decoration: BoxDecoration( // Penjelasan baris kode.
                  color: Colors.white, // Penjelasan baris kode.
                  borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                  border: Border.all(color: Colors.grey.shade200), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                child: Column( // Penjelasan baris kode.
                  children: [ // Penjelasan baris kode.
                    Row( // Penjelasan baris kode.
                      crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.
                      children: [ // Penjelasan baris kode.
                        ClipRRect( // Penjelasan baris kode.
                          borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                          child: Image.network( // Penjelasan baris kode.
                            "https://images.unsplash.com/photo-1566073771259-6a8506099945",
                            width: 62, // Penjelasan baris kode.
                            height: 62, // Penjelasan baris kode.
                            fit: BoxFit.cover, // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                        const SizedBox(width: 12), // Mendeklarasikan nilai atau constructor konstan.
                        Expanded( // Penjelasan baris kode.
                          child: Column( // Penjelasan baris kode.
                            crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.
                            children: [ // Penjelasan baris kode.
                              Text( // Menampilkan teks pada UI.
                                "YOUR BOOKING", // Mengolah data booking.
                                style: TextStyle( // Penjelasan baris kode.
                                  fontSize: 10, // Penjelasan baris kode.
                                  letterSpacing: 2, // Penjelasan baris kode.
                                  fontWeight: FontWeight.bold, // Penjelasan baris kode.
                                  color: Colors.black54, // Penjelasan baris kode.
                                ), // Penjelasan baris kode.
                              ), // Penjelasan baris kode.
                              const SizedBox(height: 7), // Mendeklarasikan nilai atau constructor konstan.

                              Text( // Menampilkan teks pada UI.
                                widget.hotelName, // Penjelasan baris kode.
                                style: const TextStyle( // Penjelasan baris kode.
                                  fontSize: 15, // Penjelasan baris kode.
                                  fontWeight: FontWeight.bold, // Penjelasan baris kode.
                                ), // Penjelasan baris kode.
                              ), // Penjelasan baris kode.
                              const SizedBox(height: 4), // Mendeklarasikan nilai atau constructor konstan.
                              Text( // Menampilkan teks pada UI.
                                "1 Room - ${widget.nights} Night - ${widget.roomName}", // Penjelasan baris kode.
                                style: TextStyle( // Penjelasan baris kode.
                                  fontSize: 12, // Penjelasan baris kode.
                                  color: Colors.black54, // Penjelasan baris kode.
                                ), // Penjelasan baris kode.
                              ), // Penjelasan baris kode.
                              const SizedBox(height: 3), // Mendeklarasikan nilai atau constructor konstan.
                              Text( // Menampilkan teks pada UI.
                                "City View", // Penjelasan baris kode.
                                style: TextStyle( // Penjelasan baris kode.
                                  fontSize: 12, // Penjelasan baris kode.
                                  color: Colors.black54, // Penjelasan baris kode.
                                ), // Penjelasan baris kode.
                              ), // Penjelasan baris kode.
                            ], // Menutup blok kode.
                          ), // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                      ], // Menutup blok kode.
                    ), // Penjelasan baris kode.
                    const SizedBox(height: 16), // Mendeklarasikan nilai atau constructor konstan.
                    Container( // Penjelasan baris kode.
                      width: double.infinity, // Penjelasan baris kode.
                      padding: const EdgeInsets.symmetric( // Penjelasan baris kode.
                        horizontal: 14, // Penjelasan baris kode.
                        vertical: 12, // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      decoration: BoxDecoration( // Penjelasan baris kode.
                        color: const Color(0xffF4F4F4), // Penjelasan baris kode.
                        borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      child: Row( // Penjelasan baris kode.
                        mainAxisAlignment: MainAxisAlignment.spaceBetween, // Penjelasan baris kode.
                        children: [ // Penjelasan baris kode.
                          const Text( // Mendeklarasikan nilai atau constructor konstan.
                            "Total Payment", // Penjelasan baris kode.
                            style: TextStyle( // Penjelasan baris kode.
                              fontSize: 13, // Penjelasan baris kode.
                              color: Colors.black54, // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                          Text( // Menampilkan teks pada UI.
                            _currency.format(widget.totalPrice), // Penjelasan baris kode.
                            style: const TextStyle( // Penjelasan baris kode.
                              fontSize: 14, // Penjelasan baris kode.
                              fontWeight: FontWeight.bold, // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                        ], // Menutup blok kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ], // Menutup blok kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.

              const SizedBox(height: 20), // Mendeklarasikan nilai atau constructor konstan.

              // CARD
              Container( // Penjelasan baris kode.
                width: double.infinity, // Penjelasan baris kode.
                padding: const EdgeInsets.all(16), // Penjelasan baris kode.
                decoration: BoxDecoration( // Penjelasan baris kode.
                  color: Colors.white, // Penjelasan baris kode.
                  borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                  border: Border.all(color: Colors.grey.shade200), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                child: Column( // Penjelasan baris kode.
                  crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.
                  children: [ // Penjelasan baris kode.
                    const Text( // Mendeklarasikan nilai atau constructor konstan.
                      "PAYMENT DETAILS", // Penjelasan baris kode.
                      style: TextStyle( // Penjelasan baris kode.
                        fontWeight: FontWeight.bold, // Penjelasan baris kode.
                        letterSpacing: 1, // Penjelasan baris kode.
                        fontSize: 11, // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                    const SizedBox(height: 16), // Mendeklarasikan nilai atau constructor konstan.
                    Text( // Menampilkan teks pada UI.
                      "Bank", // Penjelasan baris kode.
                      style: TextStyle(color: Colors.grey, fontSize: 12), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                    const SizedBox(height: 4), // Mendeklarasikan nilai atau constructor konstan.
                    Text( // Menampilkan teks pada UI.
                      widget.paymentMethod, // Penjelasan baris kode.
                      style: TextStyle( // Penjelasan baris kode.
                        fontSize: 14, // Penjelasan baris kode.
                        fontWeight: FontWeight.bold, // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                    const SizedBox(height: 12), // Mendeklarasikan nilai atau constructor konstan.
                    Text( // Menampilkan teks pada UI.
                      _currency.format(widget.totalPrice), // Penjelasan baris kode.
                      style: const TextStyle( // Penjelasan baris kode.
                        fontSize: 15, // Penjelasan baris kode.
                        fontWeight: FontWeight.bold, // Penjelasan baris kode.
                        color: AppColors.primary, // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                    const SizedBox(height: 16), // Mendeklarasikan nilai atau constructor konstan.
                    Divider(color: Colors.grey.shade300), // Penjelasan baris kode.
                    const SizedBox(height: 16), // Mendeklarasikan nilai atau constructor konstan.
                    const Text( // Mendeklarasikan nilai atau constructor konstan.
                      "Virtual Account Number", // Penjelasan baris kode.
                      style: TextStyle(color: Colors.grey, fontSize: 12), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                    const SizedBox(height: 7), // Mendeklarasikan nilai atau constructor konstan.
                    Row( // Penjelasan baris kode.
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Penjelasan baris kode.
                      children: [ // Penjelasan baris kode.
                        const Expanded( // Mendeklarasikan nilai atau constructor konstan.
                          child: Text( // Menampilkan teks pada UI.
                            "881234567890", // Penjelasan baris kode.
                            style: TextStyle( // Penjelasan baris kode.
                              fontSize: 15, // Penjelasan baris kode.
                              letterSpacing: 2, // Penjelasan baris kode.
                              fontWeight: FontWeight.bold, // Penjelasan baris kode.
                              color: AppColors.primary, // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                        ), // Penjelasan baris kode.
                        TextButton.icon( // Menampilkan ikon pada UI.
                          onPressed: () {}, // Penjelasan baris kode.
                          icon: const Icon(Icons.copy), // Menampilkan ikon pada UI.
                          label: const Text("Copy"), // Menampilkan teks pada UI.
                        ), // Penjelasan baris kode.
                      ], // Menutup blok kode.
                    ), // Penjelasan baris kode.
                    const SizedBox(height: 20), // Mendeklarasikan nilai atau constructor konstan.
                    Container( // Penjelasan baris kode.
                      width: double.infinity, // Penjelasan baris kode.
                      padding: const EdgeInsets.all(14), // Penjelasan baris kode.
                      decoration: BoxDecoration( // Penjelasan baris kode.
                        color: Colors.grey.shade100, // Penjelasan baris kode.
                        borderRadius: BorderRadius.circular(8), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      child: Column( // Penjelasan baris kode.
                        crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.
                        children: const [ // Penjelasan baris kode.
                          Text( // Menampilkan teks pada UI.
                            "Transfer Steps", // Penjelasan baris kode.
                            style: TextStyle(fontWeight: FontWeight.bold), // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                          SizedBox(height: 12), // Penjelasan baris kode.
                          Text("1. Login to m-BCA app"), // Menampilkan teks pada UI.
                          SizedBox(height: 7), // Penjelasan baris kode.
                          Text("2. Select m-Transfer menu"), // Menampilkan teks pada UI.
                          SizedBox(height: 7), // Penjelasan baris kode.
                          Text("3. Select BCA Virtual Account"), // Menampilkan teks pada UI.
                          SizedBox(height: 7), // Penjelasan baris kode.
                          Text("4. Enter Virtual Account Number"), // Menampilkan teks pada UI.
                          SizedBox(height: 7), // Penjelasan baris kode.
                          Text("5. Complete transaction"), // Menampilkan teks pada UI.
                        ], // Menutup blok kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ], // Menutup blok kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.
            ], // Menutup blok kode.
          ), // Penjelasan baris kode.
        ), // Penjelasan baris kode.
      ), // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.
} // Menutup blok kode.

