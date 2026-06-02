import 'dart:convert';

import 'package:http/http.dart';

import '../models/addon_model.dart';
import 'api_config.dart';

class BookingClient {
  static Future<Response> create({
    required int roomId,
    required DateTime checkIn,
    required DateTime checkOut,
    required int guestTotal,
    required List<AddonModel> selectedAddons,
  }) async {
    try {
      final addonsList = selectedAddons.map((addon) {
        return {"id": addon.id, "qty": addon.qty};
      }).toList();

      final bookingData = {
        "room_id": roomId,
        "check_in": _formatDate(checkIn),
        "check_out": _formatDate(checkOut),
        "guest_total": guestTotal,
        "addons": addonsList,
      };

      final response = await post(
        ApiConfig.uri('bookings'),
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
