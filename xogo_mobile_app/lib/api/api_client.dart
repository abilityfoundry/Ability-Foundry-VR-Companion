import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

/// A response from the API that wasn't a success.
class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message);

  final int statusCode;

  /// The API's error code, such as `account_required`. Empty if there was none.
  final String code;
  final String message;

  @override
  String toString() => message;
}

/// Talks to the Ability Arcade API. Firebase only proves who the Caretaker is:
/// every request carries their ID token, and all data lives behind the API.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  static const String baseUrl = 'https://abilityarcade.com';

  final http.Client _http = http.Client();

  Future<String?> idToken({bool forceRefresh = false}) async {
    return FirebaseAuth.instance.currentUser?.getIdToken(forceRefresh);
  }

  Future<dynamic> get(String path, {Map<String, String>? query}) {
    return _sendJson('GET', path, query: query);
  }

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) {
    return _sendJson('POST', path, body: body ?? const {});
  }

  Future<dynamic> put(String path, Map<String, dynamic> body) {
    return _sendJson('PUT', path, body: body);
  }

  Future<dynamic> delete(String path, [Map<String, dynamic>? body]) {
    return _sendJson('DELETE', path, body: body);
  }

  /// Sends raw bytes, such as an avatar photo.
  Future<dynamic> putBytes(String path, List<int> bytes, String contentType) {
    return _send(
      'PUT',
      Uri.parse('$baseUrl$path'),
      bytes: bytes,
      contentType: contentType,
    );
  }

  Future<dynamic> _sendJson(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) {
    return _send(
      method,
      Uri.parse('$baseUrl$path').replace(queryParameters: query),
      bytes: body == null ? null : utf8.encode(jsonEncode(body)),
      contentType: body == null ? null : 'application/json',
    );
  }

  Future<dynamic> _send(
    String method,
    Uri uri, {
    List<int>? bytes,
    String? contentType,
  }) async {
    http.Response response =
        await _request(method, uri, bytes, contentType, forceRefresh: false);

    // The token can expire between Firebase handing it out and the API reading it.
    if (response.statusCode == 401) {
      response =
          await _request(method, uri, bytes, contentType, forceRefresh: true);
    }

    final dynamic decoded = _decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final Map<dynamic, dynamic> error = decoded is Map ? decoded : const {};
    throw ApiException(
      response.statusCode,
      error['error']?.toString() ?? '',
      error['message']?.toString() ??
          'Something went wrong. Please try again.',
    );
  }

  Future<http.Response> _request(
    String method,
    Uri uri,
    List<int>? bytes,
    String? contentType, {
    required bool forceRefresh,
  }) async {
    final String? token = await idToken(forceRefresh: forceRefresh);
    final request = http.Request(method, uri);
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    if (bytes != null) {
      request.bodyBytes = bytes;
      request.headers['Content-Type'] = contentType!;
    }
    return http.Response.fromStream(await _http.send(request));
  }

  dynamic _decode(String body) {
    if (body.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }
}
