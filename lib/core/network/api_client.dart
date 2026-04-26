import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:my_app/core/network/api_constants.dart';
import 'package:my_app/core/network/api_exception.dart';
import 'package:my_app/core/network/api_session.dart';

class ApiClient {
  ApiClient({required ApiSession session, http.Client? httpClient})
    : _session = session,
      _httpClient = httpClient ?? http.Client();

  final ApiSession _session;
  final http.Client _httpClient;

  Future<Map<String, dynamic>> get(String path) async {
    final response = await _httpClient.get(_uri(path), headers: _headers());
    return _parseObject(response);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _httpClient.post(
      _uri(path),
      headers: _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    return _parseObject(response);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final response = await _httpClient.patch(
      _uri(path),
      headers: _headers(),
      body: body == null ? null : jsonEncode(body),
    );
    return _parseObject(response);
  }

  Uri _uri(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('${ApiConstants.baseUrl}$normalizedPath');
  }

  Map<String, String> _headers() {
    final headers = <String, String>{'Content-Type': 'application/json'};
    final userId = _session.userId;
    if (userId != null && userId.isNotEmpty) {
      headers['x-user-id'] = userId;
    }
    return headers;
  }

  Map<String, dynamic> _parseObject(http.Response response) {
    final raw = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        (raw['message'] ?? 'Request failed').toString(),
        statusCode: response.statusCode,
      );
    }
    return raw;
  }
}
