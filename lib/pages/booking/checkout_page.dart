// Halaman ini menampilkan checkout booking, ringkasan biaya, dan pilihan pembayaran.
import 'package:flutter/material.dart';
import '../../widgets/booking_summary.dart';
import '../../widgets/payment_method_tile.dart';
import 'bank_transfer_page.dart';
import 'qris_payment_page.dart';
import '../../models/addon_model.dart';
import '../../client/payment_client.dart';
import '../../widgets/inline_error_box.dart';
import 'dart:convert';

class CheckoutPage extends StatefulWidget {
  final int
  bookingId; // ID booking dari backend yang dipakai saat membuat payment.
  final String
  bookingCode; // Kode booking yang ditampilkan di pembayaran, QR, dan receipt.
  final String roomName; // Nama kamar yang dipakai di ringkasan checkout.
  final int
  nights; // Jumlah malam untuk menghitung dan menampilkan lama menginap.
  final int roomPrice; // Total harga kamar sebelum add-on dan admin fee.
  final int addonPrice; // Total harga add-on yang ikut dibayar.
  final int totalPrice; // Subtotal booking sebelum admin fee 2%.
  final DateTime checkIn; // Tanggal mulai menginap.
  final DateTime checkOut; // Tanggal selesai menginap.
  final String? pdfReceipt; // Path PDF receipt dari backend untuk isi QR.
  final String hotelName; // Nama hotel untuk detail payment dan receipt.
  final String hotelAddress; // Alamat hotel untuk detail payment dan receipt.
  final String? hotelThumbnail; // Gambar hotel opsional untuk kartu checkout.
  final List<AddonModel>
  selectedAddons; // Add-on yang dipilih user saat booking.

  const CheckoutPage({
    super.key,
    required this.bookingId,
    required this.bookingCode,
    required this.roomName,
    required this.nights,
    required this.roomPrice,
    required this.addonPrice,
    required this.totalPrice,
    required this.checkIn,
    required this.checkOut,
    this.pdfReceipt,
    required this.hotelName,
    required this.hotelAddress,
    this.hotelThumbnail,
    required this.selectedAddons,
  });

  // Membuat state untuk menyimpan pilihan payment dan proses checkout booking.
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const Color primaryBlue = Color(0xff4054B2);
  String selectedPayment = ""; // Metode pembayaran aktif yang dipilih user.
  bool isProcessing = false; // Mencegah user menekan confirm berkali-kali.
  String?
  paymentError; // Pesan error yang ditampilkan jika request payment gagal.

  // Fallback visual saat thumbnail hotel kosong atau gagal dimuat.
  Widget _hotelImageFallback() {
    return Container(
      width: 72,
      height: 72,
      color: Colors.grey.shade300,
      child: const Icon(Icons.hotel, size: 36),
    );
  }

  // Membuat record payment untuk booking ini, menghitung admin fee,
  // lalu mengarahkan user ke halaman instruksi sesuai metode payment.
  Future<void> _processPayment() async {
    if (isProcessing) return;

    setState(() {
      isProcessing = true;
      paymentError = null;
    });

    final adminFee = (widget.totalPrice * 0.02).round();
    final grandTotal = widget.totalPrice + adminFee;

    try {
      final response = await PaymentClient.create(
        bookingId: widget.bookingId,
        paymentMethod: selectedPayment,
        paymentStatus: 'success',
      );

      if (!mounted) return;

      final data = json.decode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // QRIS punya halaman khusus untuk simulasi pembayaran QR.
        // Metode lain diarahkan ke halaman instruksi transfer bank.
        if (selectedPayment == "QRIS") {
          Navigator.pushReplacement(
            //pushReplacement artinya halaman checkout diganti dengan halaman baru.
            context,
            MaterialPageRoute(
              builder: (_) => QRISPaymentPage(
                bookingCode: widget.bookingCode,
                totalPrice: grandTotal,
                roomPrice: widget.roomPrice,
                addonPrice: widget.addonPrice,
                adminFee: adminFee,
                hotelName: widget.hotelName,
                hotelAddress: widget.hotelAddress,
                roomName: widget.roomName,
                nights: widget.nights,
                checkIn: widget.checkIn,
                checkOut: widget.checkOut,
                pdfReceipt: widget.pdfReceipt,
                selectedAddons: widget.selectedAddons,
                paymentMethod: selectedPayment,
              ),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => BankTransferPage(
                bookingCode: widget.bookingCode,
                totalPrice: grandTotal,
                roomPrice: widget.roomPrice,
                addonPrice: widget.addonPrice,
                adminFee: adminFee,
                nights: widget.nights,
                roomName: widget.roomName,
                hotelName: widget.hotelName,
                hotelAddress: widget.hotelAddress,
                checkIn: widget.checkIn,
                checkOut: widget.checkOut,
                pdfReceipt: widget.pdfReceipt,
                selectedAddons: widget.selectedAddons,
                paymentMethod: selectedPayment,
              ),
            ),
          );
        }
      } else {
        setState(() {
          paymentError = _messageFromPayload(data, fallback: "Payment failed");
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        paymentError = _cleanErrorMessage(e);
      });
    } finally {
      if (mounted) {
        setState(() => isProcessing = false);
      }
    }
  }

  // Mengambil pesan error dari payload payment backend.
  String _messageFromPayload(dynamic payload, {required String fallback}) {
    // Backend kadang mengirim error sebagai message biasa,
    // kadang sebagai errors[field], jadi helper ini mengambil pesan paling mudah dibaca.
    if (payload is Map<String, dynamic>) {
      final message = payload['message']?.toString();
      if (message != null && message.isNotEmpty) return message;

      final errors = payload['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;
        if (firstError is List && firstError.isNotEmpty) {
          return firstError.first.toString();
        }
        if (firstError is String && firstError.isNotEmpty) return firstError;
      }
    }

    return fallback;
  }

  // Membersihkan error payment sebelum ditampilkan ke user.
  String _cleanErrorMessage(Object error) {
    // Error dari client bisa berupa JSON string atau Exception biasa.
    // Kalau JSON, parse agar user melihat pesan backend, bukan teks mentah.
    final text = error.toString().replaceFirst('Exception: ', '');
    if (text.trim().startsWith('{')) {
      try {
        return _messageFromPayload(
          json.decode(text),
          fallback: "Payment failed. Please try again.",
        );
      } catch (_) {
        return "Payment failed. Please try again.";
      }
    }

    return text.replaceFirst('Error: ', '');
  }

  // Menampilkan dialog konfirmasi sebelum payment booking dibuat.
  void showConfirmDialog() {
    // Dialog ini menjadi konfirmasi terakhir sebelum payment dibuat di backend.
    showDialog(
      context: context,
      barrierDismissible: false, //Dialog tidak bisa ditutup dengan tap luar.
      builder: (context) {
        return Dialog( // DIALOG KONFIRMASI SEBELUM USER MEMBUAT PAYMENT
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min, //Column hanya setinggi kontennya.
              children: [
                const Text( // JUDUL DIALOG UNTUK MEMASTIKAN USER MAU LANJUT BAYAR
                  "Confirm Payment?",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
                Container( // LINGKARAN HIJAU SEBAGAI ICON BERHASIL/SIAP KONFIRMASI
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    color: Color(0xffB9F07E),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 28),
                SizedBox( // UKURAN TOMBOL CONFIRM DI DALAM DIALOG
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton( // TOMBOL UNTUK MENJALANKAN PROSES PAYMENT
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context); // TUTUP DIALOG CONFIRM
                      _processPayment(); // BUAT PAYMENT KE BACKEND DAN LANJUT KE HALAMAN METODE BAYAR
                    },
                    child: isProcessing
                        ? const SizedBox( // LOADING KECIL SAAT PAYMENT SEDANG DIPROSES
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "Confirm",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Menyusun tampilan checkout booking, ringkasan biaya, dan pilihan payment.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Booking",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView( // AREA SCROLL UNTUK RINGKASAN BOOKING DAN PILIHAN PAYMENT
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row( // BAGIAN INFORMASI HOTEL YANG AKAN DIBAYAR
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child:
                            widget.hotelThumbnail != null &&
                                widget.hotelThumbnail!.isNotEmpty
                            ? Image.network(
                                widget.hotelThumbnail!,
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                                errorBuilder: (context, _, _) =>
                                    _hotelImageFallback(),
                              )
                            : _hotelImageFallback(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.hotelName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.hotelAddress,
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  BookingSummary( // BAGIAN RINGKASAN BOOKING, TANGGAL, ADD-ON, DAN TOTAL HARGA
                    roomName: widget.roomName,
                    nights: widget.nights,
                    roomPrice: widget.roomPrice,
                    addonPrice: widget.addonPrice,
                    totalPrice: widget.totalPrice,
                    checkIn: widget.checkIn,
                    checkOut: widget.checkOut,
                    selectedAddons: widget.selectedAddons,
                  ),
                  const SizedBox(height: 24),
                  const Text( // JUDUL BAGIAN PILIHAN BANK TRANSFER
                    "Bank Transfer",
                    style: TextStyle(
                      color: primaryBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 14),
                  PaymentMethodTile( // PILIHAN PAYMENT MENGGUNAKAN BANK BCA
                    title: "Bank Central Asia (BCA)",
                    isSelected: selectedPayment == "BCA",
                    onTap: () => setState(() {
                      selectedPayment = "BCA";
                      paymentError = null;
                    }),
                  ),
                  PaymentMethodTile( // PILIHAN PAYMENT MENGGUNAKAN BANK BRI
                    title: "Bank Rakyat Indonesia (BRI)",
                    isSelected: selectedPayment == "BRI",
                    onTap: () => setState(() {
                      selectedPayment = "BRI";
                      paymentError = null;
                    }),
                  ),
                  PaymentMethodTile( // PILIHAN PAYMENT MENGGUNAKAN BANK BNI
                    title: "Bank Negara Indonesia (BNI)",
                    isSelected: selectedPayment == "BNI",
                    onTap: () => setState(() {
                      selectedPayment = "BNI";
                      paymentError = null;
                    }),
                  ),
                  const SizedBox(height: 10),
                  const Text( // JUDUL BAGIAN PILIHAN QRIS
                    "QRIS",
                    style: TextStyle(
                      color: primaryBlue,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 14),
                  PaymentMethodTile( // PILIHAN PAYMENT MENGGUNAKAN QRIS
                    title: "QRIS",
                    isSelected: selectedPayment == "QRIS",
                    onTap: () => setState(() {
                      selectedPayment = "QRIS";
                      paymentError = null;
                    }),
                  ),
                  if (paymentError != null) ...[
                    const SizedBox(height: 12),
                    InlineErrorBox(message: paymentError!), // PESAN ERROR JIKA PAYMENT GAGAL ATAU BELUM DIPILIH
                  ],
                ],
              ),
            ),
          ),
          Container( // BOTTOM BAR UNTUK TOMBOL PAYMENT
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  blurRadius: 10,
                  color: Colors.black.withValues(alpha: 0.05),
                ),
              ],
            ),
            child: SizedBox( // UKURAN TOMBOL PAYMENT DIBUAT PENUH SELEBAR LAYAR
              width: double.infinity,
              height: 58,
              child: ElevatedButton( // TOMBOL UNTUK MEMBUKA DIALOG KONFIRMASI PAYMENT
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  if (selectedPayment.isEmpty) {
                    setState(() {
                      paymentError = "Please select a payment method.";
                    });
                    return;
                  }
                  showConfirmDialog(); // BUKA DIALOG KONFIRMASI SETELAH PAYMENT METHOD DIPILIH
                },
                child: const Text(
                  "Payment",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
