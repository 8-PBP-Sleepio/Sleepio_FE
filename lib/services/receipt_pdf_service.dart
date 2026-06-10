import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/addon_model.dart';

class ReceiptPdfData {
  const ReceiptPdfData({
    required this.bookingCode,
    required this.hotelName,
    required this.hotelAddress,
    required this.roomName,
    required this.nights,
    required this.roomPrice,
    required this.adminFee,
    required this.addonPrice,
    required this.totalPrice,
    required this.checkIn,
    required this.checkOut,
    required this.selectedAddons,
    this.bookingDate,
    this.guestName = '-',
    this.guestEmail = '-',
    this.guestPhone = '-',
    this.paymentMethod = 'Paid',
  });

  final String bookingCode;
  final String hotelName;
  final String hotelAddress;
  final String roomName;
  final int nights;
  final int roomPrice;
  final int adminFee;
  final int addonPrice;
  final int totalPrice;
  final DateTime checkIn;
  final DateTime checkOut;
  final List<AddonModel> selectedAddons;
  final DateTime? bookingDate;
  final String guestName;
  final String guestEmail;
  final String guestPhone;
  final String paymentMethod;
}

class ReceiptPdfService {
  const ReceiptPdfService._();

  static const previewPageFormat = PdfPageFormat(420, 800);
  static const printPageFormat = PdfPageFormat.a4;
  static const _headerPath = 'assets/images/sleepio_receipt_header.jpg';
  static const _primaryBlue = PdfColor(0.13, 0.33, 0.69);
  static const _softBlue = PdfColor(0.92, 0.95, 0.99);
  static const _sectionFill = PdfColor(0.90, 0.93, 0.97);
  static const _lineColor = PdfColor(0.80, 0.85, 0.91);

  static Future<Uint8List> buildReceiptPdf(ReceiptPdfData data) async {
    final headerBytes = await rootBundle.load(_headerPath);
    final headerImage = pw.MemoryImage(headerBytes.buffer.asUint8List());
    final activeAddons = data.selectedAddons
        .where((addon) => addon.qty > 0)
        .toList();
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(420, _receiptHeight(activeAddons.length)),
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Container(
          color: PdfColors.white,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: _receiptContent(
              headerImage: headerImage,
              data: data,
              activeAddons: activeAddons,
              headerHeight: 160,
              horizontalPadding: 32,
              bottomPadding: 22,
            ),
          ),
        ),
      ),
    );

    return pdf.save();
  }

  static Future<Uint8List> buildReceiptPdfForPrint(
    PdfPageFormat format,
    ReceiptPdfData data,
  ) async {
    final headerBytes = await rootBundle.load(_headerPath);
    final headerImage = pw.MemoryImage(headerBytes.buffer.asUint8List());
    final activeAddons = data.selectedAddons
        .where((addon) => addon.qty > 0)
        .toList();
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: printPageFormat,
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Container(
          color: _softBlue,
          alignment: pw.Alignment.topCenter,
          padding: const pw.EdgeInsets.symmetric(horizontal: 54, vertical: 28),
          child: pw.Container(
            width: 420,
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(8),
              boxShadow: [
                pw.BoxShadow(
                  color: PdfColors.grey400,
                  blurRadius: 6,
                  offset: const PdfPoint(0, 2),
                ),
              ],
            ),
            child: pw.ClipRRect(
              horizontalRadius: 8,
              verticalRadius: 8,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: _receiptContent(
                  headerImage: headerImage,
                  data: data,
                  activeAddons: activeAddons,
                  headerHeight: 122,
                  horizontalPadding: 28,
                  bottomPadding: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return pdf.save();
  }

  static double _receiptHeight(int addonCount) {
    return 760 + (addonCount * 22);
  }

  static List<pw.Widget> _receiptContent({
    required pw.MemoryImage headerImage,
    required ReceiptPdfData data,
    required List<AddonModel> activeAddons,
    required double headerHeight,
    required double horizontalPadding,
    required double bottomPadding,
  }) {
    return [
      _brandHeader(headerImage, height: headerHeight),
      pw.Padding(
        padding: pw.EdgeInsets.fromLTRB(
          horizontalPadding,
          14,
          horizontalPadding,
          bottomPadding,
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            _hotelName(data.hotelName),
            _divider(),
            _receiptTitle(),
            _divider(),
            _bookingDetails(data),
            pw.SizedBox(height: 8),
            _sectionLabel('Hotel'),
            _infoRow('Hotel Name:', data.hotelName),
            _infoRow('Room Type:', data.roomName),
            _infoRow('Hotel Address:', data.hotelAddress),
            _infoRow('Check-In:', _formatDate(data.checkIn)),
            _infoRow('Check-Out:', _formatDate(data.checkOut)),
            _infoRow('Duration:', '${data.nights} Nights'),
            pw.SizedBox(height: 8),
            _sectionLabel('Price Details'),
            _priceDetails(data, activeAddons),
            pw.SizedBox(height: 16),
            _qrCode(data),
            pw.SizedBox(height: 10),
            _divider(),
            _footer(),
          ],
        ),
      ),
    ];
  }

  static String fileNameFor(ReceiptPdfData data) {
    final cleanCode = data.bookingCode.replaceAll(
      RegExp(r'[^A-Za-z0-9_-]'),
      '',
    );
    final suffix = cleanCode.isEmpty ? 'booking' : cleanCode;
    return 'sleepio_receipt_$suffix.pdf';
  }

  static pw.Widget _brandHeader(pw.MemoryImage headerImage, {double? height}) {
    return pw.Container(
      height: height ?? 160,
      decoration: pw.BoxDecoration(
        image: pw.DecorationImage(image: headerImage, fit: pw.BoxFit.cover),
      ),
    );
  }

  static pw.Widget _hotelName(String hotelName) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.center,
      children: [
        pw.Container(
          width: 18,
          height: 18,
          alignment: pw.Alignment.center,
          decoration: const pw.BoxDecoration(
            color: _primaryBlue,
            shape: pw.BoxShape.circle,
          ),
          child: pw.Text(
            'H',
            style: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.SizedBox(width: 6),
        pw.Flexible(
          child: pw.Text(
            hotelName,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold),
          ),
        ),
      ],
    );
  }

  static pw.Widget _receiptTitle() {
    return pw.Text(
      'HOTEL BOOKING RECEIPT',
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(
        color: _primaryBlue,
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      ),
    );
  }

  static pw.Widget _bookingDetails(ReceiptPdfData data) {
    final bookingDate = data.bookingDate ?? DateTime.now();

    return pw.Column(
      children: [
        _infoRow('Order Number:', data.bookingCode),
        _infoRow('Booking Date:', _formatDate(bookingDate)),
        _infoRow('Name:', data.guestName),
        _infoRow('Email:', data.guestEmail),
        _infoRow('Phone Number:', data.guestPhone),
      ],
    );
  }

  static pw.Widget _sectionLabel(String title) {
    return pw.Container(
      height: 22,
      alignment: pw.Alignment.centerLeft,
      padding: const pw.EdgeInsets.symmetric(horizontal: 10),
      color: _sectionFill,
      child: pw.Text(
        title,
        style: pw.TextStyle(
          color: _primaryBlue,
          fontSize: 9.5,
          fontWeight: pw.FontWeight.bold,
        ),
      ),
    );
  }

  static pw.Widget _infoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.fromLTRB(10, 3.8, 0, 3.8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 104,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(value, style: const pw.TextStyle(fontSize: 8.5)),
          ),
        ],
      ),
    );
  }

  static pw.Widget _priceDetails(
    ReceiptPdfData data,
    List<AddonModel> activeAddons,
  ) {
    final addonRows = activeAddons.map(
      (addon) => _priceRow(
        '${addon.title} x${addon.qty}',
        _formatCurrency(addon.price * addon.qty),
        indent: 12,
      ),
    );

    return pw.Column(
      children: [
        _priceRow('Room Price', _formatCurrency(data.roomPrice)),
        _priceRow('Admin Fee', _formatCurrency(data.adminFee)),
        _priceRow(
          'Add-ons',
          activeAddons.isEmpty ? '-' : _formatCurrency(data.addonPrice),
        ),
        ...addonRows,
        pw.SizedBox(height: 3),
        pw.Container(
          height: 24,
          alignment: pw.Alignment.center,
          padding: const pw.EdgeInsets.symmetric(horizontal: 10),
          color: _sectionFill,
          child: _priceRow(
            'Total',
            _formatCurrency(data.totalPrice),
            isBold: true,
          ),
        ),
      ],
    );
  }

  static pw.Widget _priceRow(
    String label,
    String value, {
    bool isBold = false,
    double indent = 0,
  }) {
    final style = pw.TextStyle(
      fontSize: 8.5,
      fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );

    return pw.Padding(
      padding: pw.EdgeInsets.only(left: 10 + indent, top: 3, bottom: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(child: pw.Text(label, style: style)),
          pw.Text(value, style: style),
        ],
      ),
    );
  }

  static pw.Widget _qrCode(ReceiptPdfData data) {
    return pw.Column(
      children: [
        pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(),
          data: data.bookingCode,
          width: 96,
          height: 96,
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          'Scan to verify booking',
          style: const pw.TextStyle(fontSize: 7.5),
        ),
      ],
    );
  }

  static pw.Widget _footer() {
    return pw.Column(
      children: [
        pw.Text(
          'Thank you for your booking',
          style: const pw.TextStyle(fontSize: 7.5),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          'Please present this QR Code at check-in',
          style: const pw.TextStyle(fontSize: 7.5),
        ),
      ],
    );
  }

  static pw.Widget _divider() {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 9),
      child: pw.Container(height: 0.7, color: _lineColor),
    );
  }

  static String _formatDate(DateTime date) {
    return DateFormat('dd MMMM yyyy').format(date);
  }

  static String _formatCurrency(int value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp',
      decimalDigits: 0,
    ).format(value);
  }
}
