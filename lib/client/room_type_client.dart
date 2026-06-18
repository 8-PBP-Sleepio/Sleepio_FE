// lib/client/room_type_client.dart
import 'dart:convert'; // Decode response JSON dari backend.

import 'package:http/http.dart'; // Menggunakan request HTTP GET.

import '../models/room_type_model.dart'; // Model tipe kamar.
import 'api_config.dart'; // Helper endpoint API.

// Client ini mengambil tipe kamar berdasarkan hotel untuk halaman booking.
class RoomTypeClient {
  static Future<List<RoomTypeModel>> getRoomTypesByHotel(int hotelId) async {
    // Ambil tipe kamar dari endpoint khusus hotel room-types.
    final roomTypes = await _fetchRoomTypesEndpoint(hotelId);
    final hasBookableRoom = roomTypes.any((roomType) {
      return roomType.sampleRoomId != 0 && roomType.availableRooms > 0; // Cek apakah ada kamar yang bisa dipesan.
    });

    if (hasBookableRoom) return roomTypes; // Jika data sudah lengkap, langsung pakai.

    final roomTypesFromRooms = await _fetchRoomTypesFromHotelRooms(hotelId); // Fallback dari daftar rooms hotel.
    if (roomTypesFromRooms.isNotEmpty) return roomTypesFromRooms; // Pakai fallback jika tersedia.

    return roomTypes; // Kembalikan hasil awal jika fallback kosong.
  }

  static Future<List<RoomTypeModel>> _fetchRoomTypesEndpoint(
    int hotelId,
  ) async {
    // Request ke endpoint hotels/{id}/room-types.
    try {
      final response = await get(
        ApiConfig.uri('hotels/$hotelId/room-types'), // Endpoint tipe kamar hotel.
        headers: {"Accept": "application/json"}, // Minta response JSON.
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return []; // Kembalikan kosong jika request gagal.
      }

      final result = json.decode(response.body); // Decode response body.
      final data = _readDataList(result['data']); // Baca list data dari response.
      return data
          .whereType<Map<String, dynamic>>() // Pastikan item berbentuk map.
          .map(RoomTypeModel.fromJson) // Ubah JSON menjadi model.
          .toList();
    } catch (_) {
      return []; // Jika error, kembalikan list kosong.
    }
  }

  static Future<List<RoomTypeModel>> _fetchRoomTypesFromHotelRooms(
    int hotelId,
  ) async {
    // Fallback dengan mengambil detail hotel lalu mengelompokkan rooms.
    try {
      final response = await get(
        ApiConfig.uri('hotels/$hotelId'), // Endpoint detail hotel.
        headers: {"Accept": "application/json"}, // Minta response JSON.
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return []; // Kembalikan kosong jika request gagal.
      }

      final result = json.decode(response.body); // Decode response body.
      final hotel = result['data']; // Ambil data hotel.
      final rooms = hotel is Map<String, dynamic>
          ? _readDataList(hotel['rooms']) // Ambil rooms jika data hotel valid.
          : const <dynamic>[]; // Default kosong jika format tidak sesuai.

      return _groupRoomsAsRoomTypes(rooms); // Kelompokkan rooms menjadi room types.
    } catch (_) {
      return []; // Jika error, kembalikan list kosong.
    }
  }

  static List<RoomTypeModel> _groupRoomsAsRoomTypes(List<dynamic> rooms) {
    // Mengelompokkan banyak room menjadi beberapa tipe kamar.
    final groupedRooms = <String, List<Map<String, dynamic>>>{}; // Map untuk grup room.

    for (final room in rooms.whereType<Map<String, dynamic>>()) {
      final roomTypeId = _parseInt(room['room_type_id']); // Ambil ID tipe kamar.
      final key = roomTypeId != 0
          ? 'type_$roomTypeId' // Gunakan ID tipe sebagai key jika ada.
          : _readString(room['title'], fallback: 'room').toLowerCase(); // Pakai title sebagai fallback key.
      groupedRooms.putIfAbsent(key, () => []).add(room); // Masukkan room ke grupnya.
    }

    return groupedRooms.values.map((roomGroup) {
      final first = roomGroup.first; // Ambil room pertama sebagai referensi.
      final roomType = first['room_type'] is Map<String, dynamic>
          ? first['room_type'] as Map<String, dynamic> // Ambil object room_type jika ada.
          : null;
      final prices = roomGroup
          .map((room) => _parseInt(room['price_per_night'])) // Ambil harga setiap room.
          .where((price) => price > 0) // Buang harga kosong.
          .toList();
      final availableRooms = roomGroup.where(_isRoomAvailable).toList(); // Filter room yang tersedia.
      final sampleRoom = availableRooms.isNotEmpty
          ? availableRooms.first // Pilih room tersedia sebagai sample.
          : roomGroup.first; // Jika tidak ada, pakai room pertama.
      final roomTypeId = _parseInt(first['room_type_id']); // Ambil ID tipe kamar.
      final images = _readRoomImages(first); // Ambil gambar room.

      return RoomTypeModel(
        id: roomTypeId != 0 ? roomTypeId : _parseInt(first['id']), // ID tipe atau fallback ID room.
        name: _readString(
          roomType?['name'] ?? first['title'] ?? first['room_number'],
          fallback: 'Room',
        ), // Nama tipe kamar.
        description: _readString(
          roomType?['description'] ?? first['description'],
        ), // Deskripsi tipe kamar.
        minPrice: prices.isEmpty ? 0 : prices.reduce((a, b) => a < b ? a : b), // Harga termurah.
        maxPrice: prices.isEmpty ? 0 : prices.reduce((a, b) => a > b ? a : b), // Harga termahal.
        capacity: roomGroup
            .map((room) => _parseInt(room['capacity'], fallback: 2)) // Ambil kapasitas tiap room.
            .reduce((a, b) => a > b ? a : b), // Pilih kapasitas terbesar.
        availableRooms: availableRooms.isEmpty
            ? roomGroup.length // Jika status tidak jelas, pakai jumlah room.
            : availableRooms.length, // Jika jelas, pakai jumlah room tersedia.
        images: images, // Daftar gambar room.
        sampleRoomId: _parseInt(sampleRoom['id']), // ID room yang akan dipakai saat booking.
      );
    }).toList();
  }

  static List<dynamic> _readDataList(dynamic data) {
    // Helper untuk membaca list dari response langsung atau response paginated.
    if (data is List<dynamic>) return data; // Jika data sudah list, langsung pakai.
    if (data is Map<String, dynamic> && data['data'] is List<dynamic>) {
      return data['data'] as List<dynamic>; // Ambil list dari key data.
    }
    return const []; // Default list kosong.
  }

  static bool _isRoomAvailable(Map<String, dynamic> room) {
    // Helper untuk menentukan apakah room masih tersedia.
    final availableRoom = room['available_room']; // Cek field jumlah tersedia.
    if (availableRoom != null) return _parseInt(availableRoom) > 0; // Tersedia jika lebih dari 0.

    final status = room['status']?.toString().toLowerCase(); // Cek status room.
    if (status != null && status.isNotEmpty) {
      return status != 'booked' && status != 'unavailable'; // Tidak tersedia jika booked/unavailable.
    }

    final isAvailable = room['is_available']; // Cek field boolean ketersediaan.
    if (isAvailable is bool) return isAvailable; // Pakai nilai boolean jika ada.

    return true; // Default tersedia jika backend tidak memberi status.
  }

  static List<String> _readRoomImages(Map<String, dynamic> room) {
    // Helper untuk membaca gambar dari data room.
    final roomImages = room['room_images']; // Ambil list gambar room.
    if (roomImages is! List<dynamic>) return const []; // Kembalikan kosong jika bukan list.

    return roomImages
        .map((image) {
          if (image is Map<String, dynamic>) {
            return image['image_url']?.toString() ?? ''; // Ambil URL gambar dari object.
          }
          return image.toString(); // Jika string langsung, pakai nilainya.
        })
        .where((image) => image.isNotEmpty) // Buang URL kosong.
        .toList();
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    // Helper untuk parsing angka dengan fallback.
    if (value == null) return fallback; // Pakai fallback jika null.
    if (value is int) return value; // Pakai langsung jika int.
    if (value is double) return value.toInt(); // Ubah double ke int.
    if (value is String) return double.tryParse(value)?.toInt() ?? fallback; // Parse string angka.
    return fallback; // Fallback untuk tipe lain.
  }

  static String _readString(dynamic value, {String fallback = ''}) {
    // Helper untuk membaca string aman dari null.
    final text = value?.toString().trim(); // Ubah nilai menjadi string.
    if (text == null || text.isEmpty) return fallback; // Pakai fallback jika kosong.
    return text; // Kembalikan teks valid.
  }
}
