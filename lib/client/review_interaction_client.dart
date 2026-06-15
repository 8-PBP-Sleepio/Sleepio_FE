import 'dart:convert';

import 'package:http/http.dart' as http;

import '../services/auth_service.dart';
import 'api_config.dart';

class ReviewInteractionClient {
  const ReviewInteractionClient._();

  static Future<Map<String, dynamic>> getReview(int reviewId) async {
    final response = await http
        .get(
          ApiConfig.uri('reviews/$reviewId'),
          headers: AuthService.authHeaders,
        )
        .timeout(const Duration(seconds: 15));

    return _dataFromResponse(response);
  }

  static Future<Map<String, dynamic>> toggleLike(int reviewId) async {
    final response = await http
        .post(
          ApiConfig.uri('reviews/$reviewId/like'),
          headers: AuthService.authHeaders,
        )
        .timeout(const Duration(seconds: 15));

    return _dataFromResponse(response);
  }

  static Future<Map<String, dynamic>> postComment({
    required int reviewId,
    required String comment,
  }) async {
    final response = await http
        .post(
          ApiConfig.uri('reviews/$reviewId/comments'),
          headers: AuthService.authHeaders,
          body: jsonEncode({'comment': comment}),
        )
        .timeout(const Duration(seconds: 15));

    return _dataFromResponse(response);
  }

  static Future<void> deleteReview(int reviewId) async {
    final response = await http
        .delete(
          ApiConfig.uri('reviews/$reviewId'),
          headers: AuthService.authHeaders,
        )
        .timeout(const Duration(seconds: 15));

    final payload = _decodeBody(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_messageFromPayload(payload, response.statusCode));
    }
  }

  static Map<String, dynamic> _dataFromResponse(http.Response response) {
    final payload = _decodeBody(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_messageFromPayload(payload, response.statusCode));
    }

    final data = payload['data'];
    if (data is Map<String, dynamic>) return data;

    return <String, dynamic>{};
  }

  static Map<String, dynamic> _decodeBody(String body) {
    if (body.isEmpty) return <String, dynamic>{};

    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }

  static String _messageFromPayload(Map<String, dynamic> payload, int status) {
    final errors = payload['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      if (first is String && first.isNotEmpty) return first;
    }

    final message = payload['message']?.toString();
    if (message != null && message.isNotEmpty) return message;

    return 'Review request failed ($status).';
  }
}
