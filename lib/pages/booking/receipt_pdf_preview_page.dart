import 'package:flutter/material.dart'; // Mengimpor dependency yang dibutuhkan.
import 'package:pdf/pdf.dart'; // Mengimpor dependency yang dibutuhkan.
import 'package:printing/printing.dart'; // Mengimpor dependency yang dibutuhkan.

import '../../services/receipt_pdf_service.dart'; // Mengimpor dependency yang dibutuhkan.
import '../../theme/app_colors.dart'; // Mengimpor dependency yang dibutuhkan.

class ReceiptPdfPreviewPage extends StatelessWidget { // Mendeklarasikan class.
  const ReceiptPdfPreviewPage({super.key, required this.receiptData}); // Mendeklarasikan nilai atau constructor konstan.

  final ReceiptPdfData receiptData; // Menyimpan nilai final.

  Future<void> _printReceipt( // Menjalankan proses asynchronous.
    BuildContext context, // Penjelasan baris kode.
    LayoutCallback build, // Penjelasan baris kode.
    PdfPageFormat pageFormat, // Penjelasan baris kode.
  ) async { // Penjelasan baris kode.
    await Printing.layoutPdf( // Penjelasan baris kode.
      onLayout: (format) =>
          ReceiptPdfService.buildReceiptPdfForPrint(format, receiptData), // Penjelasan baris kode.
      name: ReceiptPdfService.fileNameFor(receiptData), // Penjelasan baris kode.
      format: ReceiptPdfService.printPageFormat, // Penjelasan baris kode.
      dynamicLayout: false, // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.

  @override // Menimpa method bawaan Flutter.
  Widget build(BuildContext context) { // Membuat widget tampilan.
    return Scaffold( // Mengembalikan nilai dari fungsi.
      backgroundColor: const Color(0xFFF3F5F9), // Penjelasan baris kode.
      appBar: AppBar( // Penjelasan baris kode.
        title: const Text( // Menampilkan teks pada UI.
          'PDF Receipt Preview', // Penjelasan baris kode.
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold), // Penjelasan baris kode.
        ), // Penjelasan baris kode.
        centerTitle: true, // Penjelasan baris kode.
        backgroundColor: Colors.white, // Penjelasan baris kode.
        foregroundColor: Colors.black, // Penjelasan baris kode.
        elevation: 0, // Penjelasan baris kode.
      ), // Penjelasan baris kode.
      body: PdfPreview( // Penjelasan baris kode.
        build: (_) => ReceiptPdfService.buildReceiptPdf(receiptData), // Penjelasan baris kode.
        initialPageFormat: ReceiptPdfService.previewPageFormat, // Penjelasan baris kode.
        pageFormats: const {'Receipt': ReceiptPdfService.previewPageFormat}, // Penjelasan baris kode.
        pdfFileName: ReceiptPdfService.fileNameFor(receiptData), // Penjelasan baris kode.
        allowPrinting: false, // Penjelasan baris kode.
        allowSharing: false, // Penjelasan baris kode.
        actions: [ // Penjelasan baris kode.
          PdfPreviewAction( // Penjelasan baris kode.
            icon: const Icon(Icons.print), // Menampilkan ikon pada UI.
            onPressed: _printReceipt, // Penjelasan baris kode.
          ), // Penjelasan baris kode.
          PdfShareAction(filename: ReceiptPdfService.fileNameFor(receiptData)), // Penjelasan baris kode.
        ], // Menutup blok kode.
        canChangePageFormat: false, // Penjelasan baris kode.
        canChangeOrientation: false, // Penjelasan baris kode.
        canDebug: false, // Penjelasan baris kode.
        dynamicLayout: false, // Penjelasan baris kode.
        scrollViewDecoration: const BoxDecoration(color: Color(0xFFF3F5F9)), // Penjelasan baris kode.
        loadingWidget: const Center( // Penjelasan baris kode.
          child: CircularProgressIndicator(color: AppColors.primary), // Penjelasan baris kode.
        ), // Penjelasan baris kode.
        onError: (context, error) { // Penjelasan baris kode.
          return Center( // Mengembalikan nilai dari fungsi.
            child: Padding( // Penjelasan baris kode.
              padding: const EdgeInsets.all(24), // Penjelasan baris kode.
              child: Text( // Menampilkan teks pada UI.
                'Failed to create receipt: $error', // Penjelasan baris kode.
                textAlign: TextAlign.center, // Penjelasan baris kode.
                style: const TextStyle(color: Colors.red), // Penjelasan baris kode.
              ), // Penjelasan baris kode.
            ), // Penjelasan baris kode.
          ); // Menutup blok kode.
        }, // Menutup blok kode.
      ), // Penjelasan baris kode.
    ); // Menutup blok kode.
  } // Menutup blok kode.
} // Menutup blok kode.

