import 'dart:convert';
import 'package:http/http.dart';

class PaymentClient {
  static final String url = 'localhost';
  static final int port = 8000;
  static final String endpoint = '/api/v1/payments';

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

      final fullUrl = 'http://$url:$port$endpoint';

      final response = await post(
        Uri.parse(fullUrl),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: json.encode(paymentData),
      );

      print("Payment Response status: ${response.statusCode}");
      print("Payment Response body: ${response.body}");

      return response;
    } catch (e) {
      return Future.error(e.toString());
    }
  }
}
