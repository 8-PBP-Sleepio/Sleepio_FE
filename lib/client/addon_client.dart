// lib/client/addon_client.dart
import 'dart:convert';
import 'package:http/http.dart';
import '../models/addon_model.dart';

class AddonClient {
  static final String url = '192.168.100.11';
  static final int port = 8000;
  static final String endpoint = '/api/v1/addons';

  static Future<List<AddonModel>> fetchAll() async {
    try {
      final fullUrl = 'http://$url:$port$endpoint';
      print("🟡 Addon URL: $fullUrl");

      final response = await get(
        Uri.parse(fullUrl),
        headers: {"Accept": "application/json"},
      );

      print("🟢 Addon Response status: ${response.statusCode}");
      print(
        "🟢 Addon Response body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}",
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(response.body);
      }

      final result = json.decode(response.body);

      // 🔥 Cek struktur response
      print("🔍 result['data'] type: ${result['data'].runtimeType}");

      // Addons juga paginated: data di result['data']['data']
      final addonsData = result['data']['data'];

      print("✅ Raw addons count: ${addonsData.length}");

      final List<AddonModel> addons = [];
      for (var addonJson in addonsData) {
        try {
          final addon = AddonModel.fromJson(addonJson);
          addons.add(addon);
          print("✅ Addon added: ${addon.title} - ${addon.price}");
        } catch (e) {
          print("⚠️ Error parsing addon: $e");
        }
      }

      print("✅ Total addons parsed: ${addons.length}");
      return addons;
    } catch (e) {
      print("🔴 Addon Error: $e");
      return [];
    }
  }
}
