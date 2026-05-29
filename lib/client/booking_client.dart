import 'dart:convert';
import 'package:http/http.dart';
import '../models/addon_model.dart';

class BookingClient {
  static final String url = '192.168.100.11';
  static final int port = 8000;
  static final String endpoint = '/api/v1/bookings';

  static Future<Response> create({
    required int roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guestTotal,
    required List<AddonModel> selectedAddons,
  }) async {
    try {
      // Format addons sesuai yang diharapkan backend: [{id: 1, qty: 2}]
      final addonsList = selectedAddons.map((addon) {
        return {"id": addon.id, "qty": addon.qty};
      }).toList();

      final Map<String, dynamic> bookingData = {
        "room_id": roomId,
        "check_in": _formatDate(checkIn),
        "check_out": _formatDate(checkOut),
        "guest_total": guestTotal,
        "addons": addonsList,
      };

      final fullUrl = 'http://$url:$port$endpoint';

      final response = await post(
        Uri.parse(fullUrl),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: json.encode(bookingData),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }

      return response;
    } catch (e) {
      return Future.error(e.toString());
    }
  }

  static String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
