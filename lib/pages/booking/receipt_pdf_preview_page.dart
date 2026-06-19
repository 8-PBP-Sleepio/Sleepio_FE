import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../services/receipt_pdf_service.dart';
import '../../theme/app_colors.dart';

class ReceiptPdfPreviewPage extends StatelessWidget {
  const ReceiptPdfPreviewPage({super.key, required this.receiptData});

  final ReceiptPdfData receiptData; // Data booking yang akan dirender menjadi PDF receipt.

  // Mencetak receipt dengan ukuran print, berbeda dari ukuran preview di layar.
  Future<void> _printReceipt(
    BuildContext context,
    LayoutCallback build,
    PdfPageFormat pageFormat,
  ) async {
    await Printing.layoutPdf(
      onLayout: (format) =>
          ReceiptPdfService.buildReceiptPdfForPrint(format, receiptData),
      name: ReceiptPdfService.fileNameFor(receiptData),
      format: ReceiptPdfService.printPageFormat,
      dynamicLayout: false,
    );
  }

  // Menyusun tampilan preview PDF receipt booking.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F5F9),
      appBar: AppBar(
        title: const Text(
          'PDF Receipt Preview',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: PdfPreview(
        // Preview memakai format receipt kecil agar tampil seperti struk di layar.
        build: (_) => ReceiptPdfService.buildReceiptPdf(receiptData),
        initialPageFormat: ReceiptPdfService.previewPageFormat,
        pageFormats: const {'Receipt': ReceiptPdfService.previewPageFormat},
        pdfFileName: ReceiptPdfService.fileNameFor(receiptData),
        allowPrinting: false,
        allowSharing: false,
        actions: [
          PdfPreviewAction(
            icon: const Icon(Icons.print),
            onPressed: _printReceipt,
          ),
          PdfShareAction(filename: ReceiptPdfService.fileNameFor(receiptData)),
        ],
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        dynamicLayout: false,
        scrollViewDecoration: const BoxDecoration(color: Color(0xFFF3F5F9)),
        loadingWidget: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        onError: (context, error) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Failed to create receipt: $error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        },
      ),
    );
  }
}

