import 'dart:convert'; // Mengubah data Dart menjadi JSON.

import 'package:http/http.dart'; // Memakai fungsi HTTP seperti post, patch, dan delete.

import '../models/addon_model.dart'; // Model add-on yang dipilih user.
import '../services/auth_service.dart'; // Service untuk mengambil header autentikasi.
import 'api_config.dart'; // Konfigurasi URL API.

class BookingClient { // Client khusus request API booking.
  static Future<Response> create({ // Membuat booking baru.
    required int roomId, // ID kamar yang akan dipesan.
    required DateTime checkIn, // Tanggal check-in.
    required DateTime checkOut, // Tanggal check-out.
    required int guestTotal, // Jumlah tamu.
    required List<AddonModel> selectedAddons, // Daftar add-on yang dipilih.
  }) async { // Menjalankan request secara asynchronous.
    try { // Menangani kemungkinan error request.
      final addonsList = selectedAddons.map((addon) { // Ubah add-on menjadi format API.
        return {"id": addon.id, "qty": addon.qty}; // Kirim ID add-on dan jumlahnya.
      }).toList(); // Jadikan hasil map sebagai List.

      final bookingData = { // Body data untuk membuat booking.
        "room_id": roomId, // Isi ID kamar.
        "check_in": _formatDate(checkIn), // Isi tanggal check-in format API.
        "check_out": _formatDate(checkOut), // Isi tanggal check-out format API.
        "guest_total": guestTotal, // Isi jumlah tamu.
        "addons": addonsList, // Isi daftar add-on.
      };

      final response = await post( // Kirim request POST ke API.
        ApiConfig.uri('bookings'), // Endpoint membuat booking.
        headers: AuthService.authHeaders, // Header dengan token user.
        body: json.encode(bookingData), // Body JSON untuk API.
      );

      return response; // Kembalikan response dari API.
    } catch (e) { // Tangkap error yang terjadi.
      return Future.error(e.toString()); // Kembalikan error sebagai Future.
    }
  }

  static Future<Response> cancel({required int bookingId}) async { // Membatalkan booking.
    try { // Menangani kemungkinan error request.
      final response = await patch( // Kirim request PATCH ke API.
        ApiConfig.uri('bookings/$bookingId'), // Endpoint booking berdasarkan ID.
        headers: AuthService.authHeaders, // Header autentikasi user.
        body: json.encode({"status": "cancelled"}), // Ubah status menjadi cancelled.
      );

      return response; // Kembalikan response dari API.
    } catch (e) { // Tangkap error yang terjadi.
      return Future.error(e.toString()); // Kembalikan error sebagai Future.
    }
  }

  static Future<Response> removeAddon({ // Menghapus add-on dari booking.
    required int bookingId, // ID booking yang akan diubah.
    required int addonId, // ID add-on yang akan dihapus.
  }) async { // Menjalankan request secara asynchronous.
    try { // Menangani kemungkinan error request.
      final response = await delete( // Kirim request DELETE ke API.
        ApiConfig.uri('bookings/$bookingId/addons/$addonId'), // Endpoint hapus add-on booking.
        headers: AuthService.authHeaders, // Header autentikasi user.
      );

      return response; // Kembalikan response dari API.
    } catch (e) { // Tangkap error yang terjadi.
      return Future.error(e.toString()); // Kembalikan error sebagai Future.
    }
  }

  static String _formatDate(DateTime date) { // Format tanggal agar sesuai API.
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}"; // Hasil format yyyy-MM-dd.
  }
}
