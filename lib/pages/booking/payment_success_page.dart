import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import '../../models/addon_model.dart';
import '../../services/auth_service.dart';
import '../../services/receipt_pdf_service.dart';
import '../../theme/app_colors.dart';
import 'qr_page.dart';

class PaymentSuccessPage extends StatelessWidget {
  final String bookingCode;
  final int totalPrice;
  final int roomPrice;
  final int addonPrice;
  final int adminFee;

  final String hotelName;
  final String hotelAddress;
  final String roomName;
  final int nights;
  final DateTime checkIn;
  final DateTime checkOut;
  final List<AddonModel> selectedAddons;
  final String paymentMethod;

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
    required this.selectedAddons,
    required this.paymentMethod,
  });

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

  String _userValue(List<String> keys, String fallback) {
    final user = AuthService.currentSession?.user;
    if (user == null) return fallback;

    for (final key in keys) {
      final value = user[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }

    return fallback;
  }

  Future<void> _downloadReceipt(BuildContext context) async {
    try {
      final receiptData = _receiptData;
      final bytes = await ReceiptPdfService.buildReceiptPdf(receiptData);

      await Printing.sharePdf(
        bytes: bytes,
        filename: ReceiptPdfService.fileNameFor(receiptData),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to create receipt: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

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

                  onPressed: () => _downloadReceipt(context),

                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),

                  label: const Text(
                    "Download PDF Receipt",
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
