// Halaman ini menampilkan checkout booking, ringkasan biaya, dan pilihan pembayaran.
import 'package:flutter/material.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../widgets/booking_summary.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../widgets/payment_method_tile.dart'; // Mengimpor dependency yang dibutuhkan.
import 'bank_transfer_page.dart'; // Mengimpor dependency yang dibutuhkan.
import 'qris_payment_page.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../models/addon_model.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../client/payment_client.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../widgets/inline_error_box.dart'; // Mengimpor dependency yang dibutuhkan.
import 'dart:convert'; // Mengimpor dependency yang dibutuhkan.

class CheckoutPage extends StatefulWidget { // Mendeklarasikan class.
  final int bookingId; // Menyimpan nilai final.
  final String bookingCode; // Menyimpan nilai final.
  final String roomName; // Menyimpan nilai final.
  final int nights; // Menyimpan nilai final.
  final int roomPrice; // Menyimpan nilai final.
  final int addonPrice; // Menyimpan nilai final.
  final int totalPrice; // Menyimpan nilai final.
  final DateTime checkIn; // Menyimpan nilai final.
  final DateTime checkOut; // Menyimpan nilai final.
  final String hotelName; // Menyimpan nilai final.
  final String hotelAddress; // Menyimpan nilai final.
  final String? hotelThumbnail; // Menyimpan nilai final.
  final List<AddonModel> selectedAddons; // Menyimpan nilai final.

  const CheckoutPage({ // Mendeklarasikan nilai atau constructor konstan.
    super.key, // Penjelasan baris kode.
    required this.bookingId, // Mengolah data booking.
    required this.bookingCode, // Mengolah data booking.
    required this.roomName, // Penjelasan baris kode.
    required this.nights, // Penjelasan baris kode.
    required this.roomPrice, // Penjelasan baris kode.
    required this.addonPrice, // Penjelasan baris kode.
    required this.totalPrice, // Penjelasan baris kode.
    required this.checkIn, // Penjelasan baris kode.
    required this.checkOut, // Penjelasan baris kode.
    required this.hotelName, // Penjelasan baris kode.
    required this.hotelAddress, // Penjelasan baris kode.
    this.hotelThumbnail, // Penjelasan baris kode.
    required this.selectedAddons, // Penjelasan baris kode.
  }); // Penjelasan baris kode.

  @override // Menimpa method bawaan Flutter.
  State<CheckoutPage> createState() => _CheckoutPageState(); // Penjelasan baris kode.
} // Menutup blok kode.

class _CheckoutPageState extends State<CheckoutPage> { // Mendeklarasikan class.
  static const Color primaryBlue = Color(0xff4054B2); // Mendeklarasikan member static.
  String selectedPayment = ""; // Penjelasan baris kode.
  bool isProcessing = false; // Penjelasan baris kode.
  String? paymentError; // Penjelasan baris kode.

  Widget _hotelImageFallback() { // Membuat widget tampilan.
    return Container( // Mengembalikan nilai dari fungsi.
      width: 72, // Penjelasan baris kode.
      height: 72, // Penjelasan baris kode.
      color: Colors.grey.shade300, // Penjelasan baris kode.
      child: const Icon(Icons.hotel, size: 36), // Menampilkan ikon pada UI.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  Future<void> _processPayment() async { // Menjalankan proses asynchronous.
    if (isProcessing) return; // Mengecek kondisi tertentu.

    setState(() { // Memperbarui state tampilan.
      isProcessing = true; // Penjelasan baris kode.
      paymentError = null; // Penjelasan baris kode.
    }); // Penjelasan baris kode.

    final adminFee = (widget.totalPrice * 0.02).round(); // Menyimpan nilai final.
    final grandTotal = widget.totalPrice + adminFee; // Menyimpan nilai final.

    try { // Memulai blok penanganan error.
      final response = await PaymentClient.create( // Menyimpan nilai final.
        bookingId: widget.bookingId, // Mengolah data booking.
        paymentMethod: selectedPayment, // Penjelasan baris kode.
        paymentStatus: 'success', // Penjelasan baris kode.
      ); // Menutup blok kode.

      if (!mounted) return; // Mengecek kondisi tertentu.

      final data = json.decode(response.body); // Menyimpan nilai final.

      if (response.statusCode >= 200 && response.statusCode < 300) { // Mengecek kondisi tertentu.
        if (selectedPayment == "QRIS") { // Mengecek kondisi tertentu.
          Navigator.pushReplacement( // Mengatur navigasi halaman.
            context, // Penjelasan baris kode.
            MaterialPageRoute( // Penjelasan baris kode.
              builder: (_) => QRISPaymentPage( // Penjelasan baris kode.
                bookingCode: widget.bookingCode, // Mengolah data booking.
                totalPrice: grandTotal, // Penjelasan baris kode.
                roomPrice: widget.roomPrice, // Penjelasan baris kode.
                addonPrice: widget.addonPrice, // Penjelasan baris kode.
                adminFee: adminFee, // Penjelasan baris kode.
                hotelName: widget.hotelName, // Penjelasan baris kode.
                hotelAddress: widget.hotelAddress, // Penjelasan baris kode.
                roomName: widget.roomName, // Penjelasan baris kode.
                nights: widget.nights, // Penjelasan baris kode.
                checkIn: widget.checkIn, // Penjelasan baris kode.
                checkOut: widget.checkOut, // Penjelasan baris kode.
                selectedAddons: widget.selectedAddons, // Penjelasan baris kode.
                paymentMethod: selectedPayment, // Penjelasan baris kode.
              ), // Penjelasan baris kode.
            ), // Penjelasan baris kode.
          ); // Menutup blok kode.
        } else { // Penjelasan baris kode.
          Navigator.pushReplacement( // Mengatur navigasi halaman.
            context, // Penjelasan baris kode.
            MaterialPageRoute( // Penjelasan baris kode.
              builder: (_) => BankTransferPage( // Penjelasan baris kode.
                bookingCode: widget.bookingCode, // Mengolah data booking.
                totalPrice: grandTotal, // Penjelasan baris kode.
                roomPrice: widget.roomPrice, // Penjelasan baris kode.
                addonPrice: widget.addonPrice, // Penjelasan baris kode.
                adminFee: adminFee, // Penjelasan baris kode.
                nights: widget.nights, // Penjelasan baris kode.
                roomName: widget.roomName, // Penjelasan baris kode.
                hotelName: widget.hotelName, // Penjelasan baris kode.
                hotelAddress: widget.hotelAddress, // Penjelasan baris kode.
                checkIn: widget.checkIn, // Penjelasan baris kode.
                checkOut: widget.checkOut, // Penjelasan baris kode.
                selectedAddons: widget.selectedAddons, // Penjelasan baris kode.
                paymentMethod: selectedPayment, // Penjelasan baris kode.
              ), // Penjelasan baris kode.
            ), // Penjelasan baris kode.
          ); // Menutup blok kode.
        } // Menutup blok kode.
      } else { // Penjelasan baris kode.
        setState(() { // Memperbarui state tampilan.
          paymentError = _messageFromPayload(data, fallback: "Payment failed"); // Penjelasan baris kode.
        }); // Penjelasan baris kode.
      } // Menutup blok kode.
    } catch (e) { // Penjelasan baris kode.
      if (!mounted) return; // Mengecek kondisi tertentu.

      setState(() { // Memperbarui state tampilan.
        paymentError = _cleanErrorMessage(e); // Penjelasan baris kode.
      }); // Penjelasan baris kode.
    } finally { // Penjelasan baris kode.
      if (mounted) { // Mengecek kondisi tertentu.
        setState(() => isProcessing = false); // Memperbarui state tampilan.
      } // Menutup blok kode.
    } // Menutup blok kode.
  } // Menutup blok kode.

  String _messageFromPayload(dynamic payload, {required String fallback}) { // Penjelasan baris kode.
    if (payload is Map<String, dynamic>) { // Mengecek kondisi tertentu.
      final message = payload['message']?.toString(); // Menyimpan nilai final.
      if (message != null && message.isNotEmpty) return message; // Mengecek kondisi tertentu.

      final errors = payload['errors']; // Menyimpan nilai final.
      if (errors is Map && errors.isNotEmpty) { // Mengecek kondisi tertentu.
        final firstError = errors.values.first; // Menyimpan nilai final.
        if (firstError is List && firstError.isNotEmpty) { // Mengecek kondisi tertentu.
          return firstError.first.toString(); // Mengembalikan nilai dari fungsi.
        } // Menutup blok kode.
        if (firstError is String && firstError.isNotEmpty) return firstError; // Mengecek kondisi tertentu.
      } // Menutup blok kode.
    } // Menutup blok kode.

    return fallback; // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  String _cleanErrorMessage(Object error) { // Penjelasan baris kode.
    final text = error.toString().replaceFirst('Exception: ', ''); // Menyimpan nilai final.
    if (text.trim().startsWith('{')) { // Mengecek kondisi tertentu.
      try { // Memulai blok penanganan error.
        return _messageFromPayload( // Mengembalikan nilai dari fungsi.
          json.decode(text), // Penjelasan baris kode.
          fallback: "Payment failed. Please try again.", // Penjelasan baris kode.
        ); // Menutup blok kode.
      } catch (_) { // Penjelasan baris kode.
        return "Payment failed. Please try again."; // Mengembalikan nilai dari fungsi.
      } // Menutup blok kode.
    } // Menutup blok kode.

    return text.replaceFirst('Error: ', ''); // Mengembalikan nilai dari fungsi.
  } // Menutup blok kode.

  void showConfirmDialog() { // Menjalankan aksi tanpa nilai balik.
    showDialog( // Penjelasan baris kode.
      context: context, // Penjelasan baris kode.
      barrierDismissible: false, // Penjelasan baris kode.
      builder: (context) { // Penjelasan baris kode.
        return Dialog( // Mengembalikan nilai dari fungsi.
          shape: RoundedRectangleBorder( // Penjelasan baris kode.
            borderRadius: BorderRadius.circular(24), // Penjelasan baris kode.
          ), // Penjelasan baris kode.
          child: Padding( // Penjelasan baris kode.
            padding: const EdgeInsets.all(24), // Penjelasan baris kode.
            child: Column( // Penjelasan baris kode.
              mainAxisSize: MainAxisSize.min, // Penjelasan baris kode.
              children: [ // Penjelasan baris kode.
                const Text( // Mendeklarasikan nilai atau constructor konstan.
                  "Confirm Payment?", // Penjelasan baris kode.
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                const SizedBox(height: 24), // Mendeklarasikan nilai atau constructor konstan.
                Container( // Penjelasan baris kode.
                  width: 90, // Penjelasan baris kode.
                  height: 90, // Penjelasan baris kode.
                  decoration: const BoxDecoration( // Penjelasan baris kode.
                    color: Color(0xffB9F07E), // Penjelasan baris kode.
                    shape: BoxShape.circle, // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  child: const Icon(Icons.check, size: 50, color: Colors.white), // Menampilkan ikon pada UI.
                ), // Penjelasan baris kode.
                const SizedBox(height: 28), // Mendeklarasikan nilai atau constructor konstan.
                SizedBox( // Penjelasan baris kode.
                  width: double.infinity, // Penjelasan baris kode.
                  height: 55, // Penjelasan baris kode.
                  child: ElevatedButton( // Penjelasan baris kode.
                    style: ElevatedButton.styleFrom( // Penjelasan baris kode.
                      backgroundColor: primaryBlue, // Penjelasan baris kode.
                      shape: RoundedRectangleBorder( // Penjelasan baris kode.
                        borderRadius: BorderRadius.circular(14), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                    onPressed: () { // Penjelasan baris kode.
                      Navigator.pop(context); // Mengatur navigasi halaman.
                      _processPayment(); // Penjelasan baris kode.
                    }, // Menutup blok kode.
                    child: isProcessing // Penjelasan baris kode.
                        ? const SizedBox( // Penjelasan baris kode.
                            width: 20, // Penjelasan baris kode.
                            height: 20, // Penjelasan baris kode.
                            child: CircularProgressIndicator( // Penjelasan baris kode.
                              strokeWidth: 2, // Penjelasan baris kode.
                              color: Colors.white, // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ) // Menutup blok kode.
                        : const Text( // Menampilkan teks pada UI.
                            "Confirm", // Penjelasan baris kode.
                            style: TextStyle( // Penjelasan baris kode.
                              color: Colors.white, // Penjelasan baris kode.
                              fontWeight: FontWeight.bold, // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ], // Menutup blok kode.
            ), // Penjelasan baris kode.
          ), // Penjelasan baris kode.
        ); // Menutup blok kode.
      }, // Menutup blok kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  Widget build(BuildContext context) { // Membuat widget tampilan.
    return Scaffold( // Mengembalikan nilai dari fungsi.
      backgroundColor: Colors.white, // Penjelasan baris kode.
      appBar: AppBar( // Penjelasan baris kode.
        title: const Text( // Menampilkan teks pada UI.
          "Booking", // Mengolah data booking.
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold), // Penjelasan baris kode.
        ), // Penjelasan baris kode.
        centerTitle: true, // Penjelasan baris kode.
        backgroundColor: Colors.white, // Penjelasan baris kode.
        elevation: 0, // Penjelasan baris kode.
      ), // Penjelasan baris kode.
      body: Column( // Penjelasan baris kode.
        children: [ // Penjelasan baris kode.
          Expanded( // Penjelasan baris kode.
            child: SingleChildScrollView( // Penjelasan baris kode.
              padding: const EdgeInsets.all(20), // Penjelasan baris kode.
              child: Column( // Penjelasan baris kode.
                crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.
                children: [ // Penjelasan baris kode.
                  Row( // Penjelasan baris kode.
                    children: [ // Penjelasan baris kode.
                      ClipRRect( // Penjelasan baris kode.
                        borderRadius: BorderRadius.circular(12), // Penjelasan baris kode.
                        child:
                            widget.hotelThumbnail != null && // Penjelasan baris kode.
                                widget.hotelThumbnail!.isNotEmpty // Penjelasan baris kode.
                            ? Image.network( // Penjelasan baris kode.
                                widget.hotelThumbnail!, // Penjelasan baris kode.
                                width: 72, // Penjelasan baris kode.
                                height: 72, // Penjelasan baris kode.
                                fit: BoxFit.cover, // Penjelasan baris kode.
                                errorBuilder: (context, _, _) =>
                                    _hotelImageFallback(), // Penjelasan baris kode.
                              ) // Menutup blok kode.
                            : _hotelImageFallback(), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                      const SizedBox(width: 12), // Mendeklarasikan nilai atau constructor konstan.
                      Expanded( // Penjelasan baris kode.
                        child: Column( // Penjelasan baris kode.
                          crossAxisAlignment: CrossAxisAlignment.start, // Penjelasan baris kode.
                          children: [ // Penjelasan baris kode.
                            Text( // Menampilkan teks pada UI.
                              widget.hotelName, // Penjelasan baris kode.
                              style: const TextStyle( // Penjelasan baris kode.
                                fontWeight: FontWeight.bold, // Penjelasan baris kode.
                                fontSize: 18, // Penjelasan baris kode.
                              ), // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                            const SizedBox(height: 4), // Mendeklarasikan nilai atau constructor konstan.
                            Text( // Menampilkan teks pada UI.
                              widget.hotelAddress, // Penjelasan baris kode.
                              style: const TextStyle(color: Colors.grey), // Penjelasan baris kode.
                            ), // Penjelasan baris kode.
                          ], // Menutup blok kode.
                        ), // Penjelasan baris kode.
                      ), // Penjelasan baris kode.
                    ], // Menutup blok kode.
                  ), // Penjelasan baris kode.
                  const SizedBox(height: 24), // Mendeklarasikan nilai atau constructor konstan.
                  BookingSummary( // Mengolah data booking.
                    roomName: widget.roomName, // Penjelasan baris kode.
                    nights: widget.nights, // Penjelasan baris kode.
                    roomPrice: widget.roomPrice, // Penjelasan baris kode.
                    addonPrice: widget.addonPrice, // Penjelasan baris kode.
                    totalPrice: widget.totalPrice, // Penjelasan baris kode.
                    checkIn: widget.checkIn, // Penjelasan baris kode.
                    checkOut: widget.checkOut, // Penjelasan baris kode.
                    selectedAddons: widget.selectedAddons, // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  const SizedBox(height: 24), // Mendeklarasikan nilai atau constructor konstan.
                  const Text( // Mendeklarasikan nilai atau constructor konstan.
                    "Bank Transfer", // Penjelasan baris kode.
                    style: TextStyle( // Penjelasan baris kode.
                      color: primaryBlue, // Penjelasan baris kode.
                      fontWeight: FontWeight.bold, // Penjelasan baris kode.
                      fontSize: 18, // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  const SizedBox(height: 14), // Mendeklarasikan nilai atau constructor konstan.
                  PaymentMethodTile( // Penjelasan baris kode.
                    title: "Bank Central Asia (BCA)", // Penjelasan baris kode.
                    isSelected: selectedPayment == "BCA", // Penjelasan baris kode.
                    onTap: () => setState(() { // Penjelasan baris kode.
                      selectedPayment = "BCA"; // Penjelasan baris kode.
                      paymentError = null; // Penjelasan baris kode.
                    }), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  PaymentMethodTile( // Penjelasan baris kode.
                    title: "Bank Rakyat Indonesia (BRI)", // Penjelasan baris kode.
                    isSelected: selectedPayment == "BRI", // Penjelasan baris kode.
                    onTap: () => setState(() { // Penjelasan baris kode.
                      selectedPayment = "BRI"; // Penjelasan baris kode.
                      paymentError = null; // Penjelasan baris kode.
                    }), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  PaymentMethodTile( // Penjelasan baris kode.
                    title: "Bank Negara Indonesia (BNI)", // Penjelasan baris kode.
                    isSelected: selectedPayment == "BNI", // Penjelasan baris kode.
                    onTap: () => setState(() { // Penjelasan baris kode.
                      selectedPayment = "BNI"; // Penjelasan baris kode.
                      paymentError = null; // Penjelasan baris kode.
                    }), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  const SizedBox(height: 10), // Mendeklarasikan nilai atau constructor konstan.
                  const Text( // Mendeklarasikan nilai atau constructor konstan.
                    "QRIS", // Penjelasan baris kode.
                    style: TextStyle( // Penjelasan baris kode.
                      color: primaryBlue, // Penjelasan baris kode.
                      fontWeight: FontWeight.bold, // Penjelasan baris kode.
                      fontSize: 18, // Penjelasan baris kode.
                    ), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  const SizedBox(height: 14), // Mendeklarasikan nilai atau constructor konstan.
                  PaymentMethodTile( // Penjelasan baris kode.
                    title: "QRIS", // Penjelasan baris kode.
                    isSelected: selectedPayment == "QRIS", // Penjelasan baris kode.
                    onTap: () => setState(() { // Penjelasan baris kode.
                      selectedPayment = "QRIS"; // Penjelasan baris kode.
                      paymentError = null; // Penjelasan baris kode.
                    }), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                  if (paymentError != null) ...[ // Mengecek kondisi tertentu.
                    const SizedBox(height: 12), // Mendeklarasikan nilai atau constructor konstan.
                    InlineErrorBox(message: paymentError!), // Penjelasan baris kode.
                  ], // Menutup blok kode.
                ], // Menutup blok kode.
              ), // Penjelasan baris kode.
            ), // Penjelasan baris kode.
          ), // Penjelasan baris kode.
          Container( // Penjelasan baris kode.
            padding: const EdgeInsets.all(20), // Penjelasan baris kode.
            decoration: BoxDecoration( // Penjelasan baris kode.
              color: Colors.white, // Penjelasan baris kode.
              boxShadow: [ // Penjelasan baris kode.
                BoxShadow( // Penjelasan baris kode.
                  blurRadius: 10, // Penjelasan baris kode.
                  color: Colors.black.withValues(alpha: 0.05), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ], // Menutup blok kode.
            ), // Penjelasan baris kode.
            child: SizedBox( // Penjelasan baris kode.
              width: double.infinity, // Penjelasan baris kode.
              height: 58, // Penjelasan baris kode.
              child: ElevatedButton( // Penjelasan baris kode.
                style: ElevatedButton.styleFrom( // Penjelasan baris kode.
                  backgroundColor: primaryBlue, // Penjelasan baris kode.
                  shape: RoundedRectangleBorder( // Penjelasan baris kode.
                    borderRadius: BorderRadius.circular(16), // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
                onPressed: () { // Penjelasan baris kode.
                  if (selectedPayment.isEmpty) { // Mengecek kondisi tertentu.
                    setState(() { // Memperbarui state tampilan.
                      paymentError = "Please select a payment method."; // Penjelasan baris kode.
                    }); // Penjelasan baris kode.
                    return; // Penjelasan baris kode.
                  } // Menutup blok kode.
                  showConfirmDialog(); // Penjelasan baris kode.
                }, // Menutup blok kode.
                child: const Text( // Menampilkan teks pada UI.
                  "Payment", // Penjelasan baris kode.
                  style: TextStyle( // Penjelasan baris kode.
                    color: Colors.white, // Penjelasan baris kode.
                    fontWeight: FontWeight.bold, // Penjelasan baris kode.
                    fontSize: 16, // Penjelasan baris kode.
                  ), // Penjelasan baris kode.
                ), // Penjelasan baris kode.
              ), // Penjelasan baris kode.
            ), // Penjelasan baris kode.
          ), // Penjelasan baris kode.
        ], // Menutup blok kode.
      ), // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.
} // Menutup blok kode.

