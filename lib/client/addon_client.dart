// lib/client/addon_client.dart
import 'dart:convert';

import 'package:http/http.dart';

import '../models/addon_model.dart';
import '../utils/error_message_utils.dart';
import 'api_config.dart';

class AddonClient {
  static Future<List<AddonModel>> fetchAll() async {
    try {
      final response = await get(
        ApiConfig.uri('addons'),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(messageFromResponseBody(response.body));
      }

      final result = json.decode(response.body);
      final addonsData = result['data']['data'] as List<dynamic>;

      return addonsData.map((json) => AddonModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }
}
