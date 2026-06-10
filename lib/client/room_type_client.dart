// lib/client/room_type_client.dart
import 'dart:convert';

import 'package:http/http.dart';

import '../models/room_type_model.dart';
import 'api_config.dart';

class RoomTypeClient {
  static Future<List<RoomTypeModel>> getRoomTypesByHotel(int hotelId) async {
    final roomTypes = await _fetchRoomTypesEndpoint(hotelId);
    final hasBookableRoom = roomTypes.any((roomType) {
      return roomType.sampleRoomId != 0 && roomType.availableRooms > 0;
    });

    if (hasBookableRoom) return roomTypes;

    final roomTypesFromRooms = await _fetchRoomTypesFromHotelRooms(hotelId);
    if (roomTypesFromRooms.isNotEmpty) return roomTypesFromRooms;

    return roomTypes;
  }

  static Future<List<RoomTypeModel>> _fetchRoomTypesEndpoint(
    int hotelId,
  ) async {
    try {
      final response = await get(
        ApiConfig.uri('hotels/$hotelId/room-types'),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return [];
      }

      final result = json.decode(response.body);
      final data = _readDataList(result['data']);
      return data
          .whereType<Map<String, dynamic>>()
          .map(RoomTypeModel.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<List<RoomTypeModel>> _fetchRoomTypesFromHotelRooms(
    int hotelId,
  ) async {
    try {
      final response = await get(
        ApiConfig.uri('hotels/$hotelId'),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return [];
      }

      final result = json.decode(response.body);
      final hotel = result['data'];
      final rooms = hotel is Map<String, dynamic>
          ? _readDataList(hotel['rooms'])
          : const <dynamic>[];

      return _groupRoomsAsRoomTypes(rooms);
    } catch (_) {
      return [];
    }
  }

  static List<RoomTypeModel> _groupRoomsAsRoomTypes(List<dynamic> rooms) {
    final groupedRooms = <String, List<Map<String, dynamic>>>{};

    for (final room in rooms.whereType<Map<String, dynamic>>()) {
      final roomTypeId = _parseInt(room['room_type_id']);
      final key = roomTypeId != 0
          ? 'type_$roomTypeId'
          : _readString(room['title'], fallback: 'room').toLowerCase();
      groupedRooms.putIfAbsent(key, () => []).add(room);
    }

    return groupedRooms.values.map((roomGroup) {
      final first = roomGroup.first;
      final roomType = first['room_type'] is Map<String, dynamic>
          ? first['room_type'] as Map<String, dynamic>
          : null;
      final prices = roomGroup
          .map((room) => _parseInt(room['price_per_night']))
          .where((price) => price > 0)
          .toList();
      final availableRooms = roomGroup.where(_isRoomAvailable).toList();
      final sampleRoom = availableRooms.isNotEmpty
          ? availableRooms.first
          : roomGroup.first;
      final roomTypeId = _parseInt(first['room_type_id']);
      final images = _readRoomImages(first);

      return RoomTypeModel(
        id: roomTypeId != 0 ? roomTypeId : _parseInt(first['id']),
        name: _readString(
          roomType?['name'] ?? first['title'] ?? first['room_number'],
          fallback: 'Room',
        ),
        description: _readString(
          roomType?['description'] ?? first['description'],
        ),
        minPrice: prices.isEmpty ? 0 : prices.reduce((a, b) => a < b ? a : b),
        maxPrice: prices.isEmpty ? 0 : prices.reduce((a, b) => a > b ? a : b),
        capacity: roomGroup
            .map((room) => _parseInt(room['capacity'], fallback: 2))
            .reduce((a, b) => a > b ? a : b),
        availableRooms: availableRooms.isEmpty
            ? roomGroup.length
            : availableRooms.length,
        images: images,
        sampleRoomId: _parseInt(sampleRoom['id']),
      );
    }).toList();
  }

  static List<dynamic> _readDataList(dynamic data) {
    if (data is List<dynamic>) return data;
    if (data is Map<String, dynamic> && data['data'] is List<dynamic>) {
      return data['data'] as List<dynamic>;
    }
    return const [];
  }

  static bool _isRoomAvailable(Map<String, dynamic> room) {
    final availableRoom = room['available_room'];
    if (availableRoom != null) return _parseInt(availableRoom) > 0;

    final status = room['status']?.toString().toLowerCase();
    if (status != null && status.isNotEmpty) {
      return status != 'booked' && status != 'unavailable';
    }

    final isAvailable = room['is_available'];
    if (isAvailable is bool) return isAvailable;

    return true;
  }

  static List<String> _readRoomImages(Map<String, dynamic> room) {
    final roomImages = room['room_images'];
    if (roomImages is! List<dynamic>) return const [];

    return roomImages
        .map((image) {
          if (image is Map<String, dynamic>) {
            return image['image_url']?.toString() ?? '';
          }
          return image.toString();
        })
        .where((image) => image.isNotEmpty)
        .toList();
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return double.tryParse(value)?.toInt() ?? fallback;
    return fallback;
  }

  static String _readString(dynamic value, {String fallback = ''}) {
    final text = value?.toString().trim();
    if (text == null || text.isEmpty) return fallback;
    return text;
  }
}
