import 'dart:convert'; // Mengubah data pembayaran menjadi JSON.
import 'package:http/http.dart'; // Menggunakan request HTTP.

import '../services/auth_service.dart'; // Mengambil header autentikasi user.
import 'api_config.dart'; // Membuat endpoint API.

// Client ini bertugas mengirim data pembayaran ke backend.
class PaymentClient {
  static Future<Response> create({
    required int bookingId, // ID booking yang akan dibayar.
    required String paymentMethod, // Metode pembayaran yang dipilih.
    required String paymentStatus, // Status pembayaran yang dikirim.
    // required String proofImage,
  }) async {
    try {
      final Map<String, dynamic> paymentData = {
        "booking_id": bookingId, // Hubungkan payment dengan booking.
        "payment_method": paymentMethod, // Kirim metode pembayaran.
        "payment_status": paymentStatus, // Kirim status pembayaran.
        // "proof_image": proofImage,
        // 'proof_image' => 'nullable|string',
      };

      final uri = ApiConfig.uri('payments'); // Endpoint untuk membuat payment.

      final response = await post(
        uri, // URL endpoint payment.
        headers: AuthService.authHeaders, // Header token user.
        body: json.encode(paymentData), // Body request dalam bentuk JSON.
      );

      return response; // Kembalikan response backend.
    } catch (e) {
      return Future.error(e.toString()); // Kembalikan error jika request gagal.
    }
  }
}
