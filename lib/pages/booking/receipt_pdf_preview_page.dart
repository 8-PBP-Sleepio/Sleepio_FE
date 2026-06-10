import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../services/receipt_pdf_service.dart';
import '../../theme/app_colors.dart';

class ReceiptPdfPreviewPage extends StatelessWidget {
  const ReceiptPdfPreviewPage({super.key, required this.receiptData});

  final ReceiptPdfData receiptData;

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
        build: (_) => ReceiptPdfService.buildReceiptPdf(receiptData),
        initialPageFormat: ReceiptPdfService.pageFormat,
        pageFormats: const {'A4': PdfPageFormat.a4},
        pdfFileName: ReceiptPdfService.fileNameFor(receiptData),
        allowPrinting: true,
        allowSharing: true,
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
