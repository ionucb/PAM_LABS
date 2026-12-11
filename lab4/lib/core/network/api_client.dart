import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../error/exceptions.dart';

/// Client HTTP generic: trimite cererea, verifica statusul si decodeaza
/// JSON-ul. Arunca exceptii tehnice (NetworkException, ServerException,
/// ParsingException) pe care repository-ul le transforma in Failure.
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 30),
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _http;

  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=utf-8',
  };

  /// GET – preluarea datelor.
  Future<Map<String, dynamic>> getJson(String path) =>
      _send(() => _http.get(_uri(path), headers: _headers));

  /// POST – transmiterea datelor (body serializat cu `jsonEncode`).
  Future<Map<String, dynamic>> postJson(String path, Map<String, dynamic> body) =>
      _send(() =>
          _http.post(_uri(path), headers: _headers, body: jsonEncode(body)));

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<Map<String, dynamic>> _send(
      Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw const NetworkException(
          'The server did not respond in time. Please try again.');
    } on http.ClientException catch (e) {
      throw NetworkException('Could not reach the server (${e.message}).');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException(
        response.statusCode,
        'The server returned an error (HTTP ${response.statusCode}).',
      );
    }

    // Corpul se decodeaza explicit ca UTF-8, apoi JSON-ul se parseaza
    // intr-un isolate separat ca sa nu blocheze UI-ul.
    final body = utf8.decode(response.bodyBytes);
    try {
      return await compute(decodeJsonObject, body);
    } on FormatException catch (e) {
      throw ParsingException('Invalid JSON received: ${e.message}');
    } catch (e) {
      // Eroarea poate veni "impachetata" din isolate-ul folosit de compute.
      throw ParsingException('Invalid JSON received: $e');
    }
  }

  void close() => _http.close();
}

/// Functie top-level (necesara pentru `compute`).
Map<String, dynamic> decodeJsonObject(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('Expected a JSON object');
  }
  return decoded;
}
