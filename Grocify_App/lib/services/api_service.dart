// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class ApiService {
  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.keyToken);
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<Map<String, dynamic>> get(String path, {bool auth = false}) async {
    final res = await http.get(
      Uri.parse('${AppConstants.baseUrl}$path'),
      headers: await _headers(auth: auth),
    );
    return json.decode(res.body);
  }

  static Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body,
      {bool auth = false}) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}$path'),
      headers: await _headers(auth: auth),
      body: json.encode(body),
    );
    return json.decode(res.body);
  }

  static Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body,
      {bool auth = false}) async {
    final res = await http.put(
      Uri.parse('${AppConstants.baseUrl}$path'),
      headers: await _headers(auth: auth),
      body: json.encode(body),
    );
    return json.decode(res.body);
  }

  static Future<Map<String, dynamic>> patch(String path, {Map<String, dynamic>? body,
      bool auth = false}) async {
    final res = await http.patch(
      Uri.parse('${AppConstants.baseUrl}$path'),
      headers: await _headers(auth: auth),
      body: body != null ? json.encode(body) : null,
    );
    return json.decode(res.body);
  }

  static Future<Map<String, dynamic>> delete(String path, {bool auth = false}) async {
    final res = await http.delete(
      Uri.parse('${AppConstants.baseUrl}$path'),
      headers: await _headers(auth: auth),
    );
    return json.decode(res.body);
  }
}
