import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// Address of the Spring Boot backend (suite_tp7_backend, port 8081).
//
// - Chrome / Web: the app runs on your PC, so the backend is "localhost".
// - Android Emulator: 10.0.2.2 is the special address the emulator uses
//   to reach "localhost" on your PC.
// - Real phone: replace 10.0.2.2 with the IP address of your PC
//   (use the "ipconfig" command to find it).
const String baseUrl =
    kIsWeb ? "http://localhost:8081" : "http://10.0.2.2:8081";

const Map<String, String> jsonHeaders = {"Content-Type": "application/json"};

// Error with a message that can be shown to the user.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

// GET a JSON list. Example: apiGetList("/departements")
Future<List<dynamic>> apiGetList(String path) async {
  var res = await _send(() => http.get(Uri.parse("$baseUrl$path")));
  return _decode(res) as List<dynamic>;
}

// GET a JSON object. Example: apiGet("/etudiants/E1")
Future<Map<String, dynamic>> apiGet(String path) async {
  var res = await _send(() => http.get(Uri.parse("$baseUrl$path")));
  return _decode(res) as Map<String, dynamic>;
}

// POST (add). Returns the object saved by the backend.
Future<Map<String, dynamic>> apiPost(
    String path, Map<String, dynamic> body) async {
  var res = await _send(() => http.post(
        Uri.parse("$baseUrl$path"),
        headers: jsonHeaders,
        body: jsonEncode(body),
      ));
  return _decode(res) as Map<String, dynamic>;
}

// PUT (update). Returns the object saved by the backend.
Future<Map<String, dynamic>> apiPut(
    String path, Map<String, dynamic> body) async {
  var res = await _send(() => http.put(
        Uri.parse("$baseUrl$path"),
        headers: jsonHeaders,
        body: jsonEncode(body),
      ));
  return _decode(res) as Map<String, dynamic>;
}

// DELETE
Future<void> apiDelete(String path) async {
  await _send(() => http.delete(Uri.parse("$baseUrl$path")));
}

// Sends the request and throws an ApiException if something goes wrong.
Future<http.Response> _send(Future<http.Response> Function() request) async {
  http.Response res;
  try {
    res = await request().timeout(const Duration(seconds: 10));
  } catch (_) {
    throw ApiException(
        "Impossible de joindre le serveur. Le backend est-il démarré ?");
  }
  if (res.statusCode < 200 || res.statusCode >= 300) {
    // the backend puts the error text in "message"
    String message = "Erreur ${res.statusCode}";
    try {
      var body = _decode(res);
      if (body is Map && body["message"] != null) {
        message = body["message"].toString();
      }
    } catch (_) {
      // body is not JSON: keep the default message
    }
    throw ApiException(message);
  }
  return res;
}

// utf8.decode keeps the accents (é, è...) correct
dynamic _decode(http.Response res) {
  if (res.bodyBytes.isEmpty) return null;
  return jsonDecode(utf8.decode(res.bodyBytes));
}
