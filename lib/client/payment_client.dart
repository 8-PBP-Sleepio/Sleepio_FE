import 'dart:convert';
import 'package:http/http.dart';

import '../services/auth_service.dart';
import 'api_config.dart';

class PaymentClient {
  static Future<Response> create({
    required int bookingId,
    required String paymentMethod,
    required String paymentStatus,
    // required String proofImage,
  }) async {
    try {
      final Map<String, dynamic> paymentData = {
        "booking_id": bookingId,
        "payment_method": paymentMethod,
        "payment_status": paymentStatus,
        // "proof_image": proofImage,
        // 'proof_image' => 'nullable|string',
      };

      final uri = ApiConfig.uri('payments');

      final response = await post(
        uri,
        headers: AuthService.authHeaders,
        body: json.encode(paymentData),
      );

      return response;
    } catch (e) {
      return Future.error(e.toString());
    }
  }
}
