import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../../models/addon_model.dart';
import '../../services/receipt_pdf_service.dart';
import '../../theme/app_colors.dart';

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
  final String guestName;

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
    this.guestName = 'Jane',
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
    guestName: guestName,
    paymentMethod: paymentMethod,
  );

  // QR DATA - FORMAT SIMPEL TANPA GARIS PEMBATAS
  String _getQRData() {
    final dateFormat = DateFormat('dd/MM/yyyy');
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return '''
SLEEPIO BOOKING DETAILS
Booking Code: ${bookingCode}
Guest Name: ${guestName}
Hotel: ${hotelName}
Room Type: ${roomName}
Check-in: ${dateFormat.format(checkIn)}
Check-out: ${dateFormat.format(checkOut)}
Nights: ${nights}
Room Price: ${currencyFormat.format(roomPrice)}
Add-ons: ${currencyFormat.format(addonPrice)}
Admin Fee: ${currencyFormat.format(adminFee)}
Total: ${currencyFormat.format(totalPrice)}
Payment: ${paymentMethod}
Status: PAID
''';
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
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd MMM yyyy');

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
                  // QR CODE
                  QrImageView(
                    data: _getQRData(),
                    version: QrVersions.auto,
                    size: 180,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      bookingCode,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Divider(color: Colors.grey.shade300),
                  const SizedBox(height: 14),

                  // DETAIL BOOKING
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      guestName,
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
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      roomName,
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "${dateFormat.format(checkIn)} → ${dateFormat.format(checkOut)}",
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "${nights} night(s) • ${currencyFormat.format(totalPrice)}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Payment: $paymentMethod",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // HINT TEXT
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Show this QR code to hotel staff for check-in verification",
                      style: TextStyle(fontSize: 11, color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // BUTTON DOWNLOAD PDF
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
                onPressed: () => _downloadReceipt(context),
                child: const Text(
                  "Download PDF Receipt",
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
