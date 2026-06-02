import 'dart:convert';
import 'package:http/http.dart';

import 'api_config.dart';

class PaymentClient {
  static Future<Response> create({
    required int bookingId,
    required String paymentMethod,
    required String paymentStatus,
  }) async {
    try {
      final Map<String, dynamic> paymentData = {
        "booking_id": bookingId,
        "payment_method": paymentMethod,
        "payment_status": paymentStatus,
      };

      final uri = ApiConfig.uri('payments');

      final response = await post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: json.encode(paymentData),
      );

      return response;
    } catch (e) {
      return Future.error(e.toString());
    }
  }
}
