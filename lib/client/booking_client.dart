import 'dart:convert';

import 'package:http/http.dart';

import '../models/addon_model.dart';
import '../services/auth_service.dart';
import 'api_config.dart';

// Client khusus semua request API yang mengubah data booking.
class BookingClient {
  // Membuat booking baru dari kamar, tanggal menginap, jumlah tamu, dan add-on.
  // Backend membutuhkan tanggal dalam format yyyy-MM-dd dan add-on sebagai pasangan id + qty.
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
        headers: AuthService.authHeaders,
        body: json.encode(bookingData),
      );

      return response;
    } catch (e) {
      return Future.error(e.toString());
    }
  }

  // Mengubah status booking menjadi cancelled untuk proses pembatalan.
  static Future<Response> cancel({required int bookingId}) async {
    try {
      final response = await patch(
        ApiConfig.uri('bookings/$bookingId'),
        headers: AuthService.authHeaders,
        body: json.encode({"status": "cancelled"}),
      );

      return response;
    } catch (e) {
      return Future.error(e.toString());
    }
  }

  // Menghapus satu add-on dari booking yang sudah dibuat.
  static Future<Response> removeAddon({
    required int bookingId,
    required int addonId,
  }) async {
    try {
      final response = await delete(
        ApiConfig.uri('bookings/$bookingId/addons/$addonId'),
        headers: AuthService.authHeaders,
      );

      return response;
    } catch (e) {
      return Future.error(e.toString());
    }
  }

  // Menyamakan format tanggal Flutter dengan format tanggal yang diterima API booking.
  static String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }
}
