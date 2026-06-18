import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../client/api_config.dart';
import '../../models/addon_model.dart';
import '../../services/auth_service.dart';
import '../../services/receipt_pdf_service.dart';
import '../../theme/app_colors.dart';
import 'receipt_pdf_preview_page.dart';

class QrPage extends StatelessWidget {
  final String bookingCode;
  final String hotelName;
  final String hotelAddress;
  final String roomName;
  final int nights;
  final int roomPrice;
  final int addonPrice;
  final int adminFee;
  final int totalPrice;
  final DateTime checkIn;
  final DateTime checkOut;
  final List<AddonModel> selectedAddons;
  final String paymentMethod;
  final String? guestName;
  final String? receiptDataUrl;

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
    this.receiptDataUrl,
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
    guestName: _guestName,
    guestEmail: _userValue(const ['email'], '-'),
    guestPhone: _userValue(const ['phone', 'phone_number', 'no_hp'], '-'),
    paymentMethod: paymentMethod,
  );

  String get _guestName =>
      guestName ?? _userValue(const ['name', 'username'], '-');

  String get _bookingCodeText {
    final value = bookingCode.trim();
    return value.isEmpty ? 'Booking code unavailable' : value;
  }

  String get _qrPayload {
    final bookingCodeValue = bookingCode.trim();
    if (bookingCodeValue.isNotEmpty) {
      return ApiConfig.uri(
        'receipts/${Uri.encodeComponent(bookingCodeValue)}',
      ).toString();
    }

    final receiptUrl = receiptDataUrl?.trim();
    if (receiptUrl != null && receiptUrl.isNotEmpty) return receiptUrl;

    return _bookingCodeText;
  }

  String _userValue(List<String> keys, String fallback) {
    final user = AuthService.currentSession?.user;
    if (user == null) return fallback;

    for (final key in keys) {
      final value = user[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }

    return fallback;
  }

  void _openReceiptPreview(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReceiptPdfPreviewPage(receiptData: _receiptData),
      ),
    );
  }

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
                  Container(
                    padding: const EdgeInsets.all(12),
                    color: Colors.white,
                    child: QrImageView(
                      data: _qrPayload,
                      version: QrVersions.auto,
                      size: 200,
                      gapless: false,
                      errorCorrectionLevel: QrErrorCorrectLevel.H,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: Colors.black,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Colors.black,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    _bookingCodeText,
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
