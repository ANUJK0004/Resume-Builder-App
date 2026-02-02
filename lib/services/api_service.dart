import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ApiService {
  final String baseUrl = Constants.apiBaseUrl;

  Future<dynamic> post(String endpoint, Map<String, dynamic> data, {String? token}) async {
    final response = await http
        .post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    )
        .timeout(const Duration(seconds: 15));
    return _processResponse(response);
  }

  Future<dynamic> get(String endpoint, {String? token}) async {
    final response = await http
        .get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
      },
    )
        .timeout(const Duration(seconds: 15));
    return _processResponse(response);
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> data, {String? token}) async {
    final response = await http
        .put(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    )
        .timeout(const Duration(seconds: 15));
    return _processResponse(response);
  }

  Future<dynamic> delete(String endpoint, {String? token}) async {
    final response = await http
        .delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        if (token != null) 'Authorization': 'Bearer $token',
      },
    )
        .timeout(const Duration(seconds: 15));
    return _processResponse(response);
  }

  dynamic _processResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      try {
        final error = jsonDecode(response.body);
        throw Exception(error['detail'] ?? 'Error: ${response.statusCode}');
      } catch (_) {
        throw Exception('Error: ${response.statusCode} ${response.body}');
      }
    }
  }
}