import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Change this to your deployed URL when ready
  static const String baseUrl = 'http://172.31.200.49:3000/api';

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await _getToken();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // GET
  static Future<Map<String, dynamic>> get(String path, {bool auth = false, Map<String, String>? query}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final response = await http.get(uri, headers: await _headers(auth: auth));
    return jsonDecode(response.body);
  }

  // POST
  static Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body, bool auth = false}) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(auth: auth),
      body: body != null ? jsonEncode(body) : null,
    );
    return jsonDecode(response.body);
  }

  // PUT
  static Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body, bool auth = false}) async {
    final response = await http.put(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(auth: auth),
      body: body != null ? jsonEncode(body) : null,
    );
    return jsonDecode(response.body);
  }

  // PATCH
  static Future<Map<String, dynamic>> patch(String path, {Map<String, dynamic>? body, bool auth = false}) async {
    final response = await http.patch(
      Uri.parse('$baseUrl$path'),
      headers: await _headers(auth: auth),
      body: body != null ? jsonEncode(body) : null,
    );
    return jsonDecode(response.body);
  }

  // Multipart upload (for images)
  static Future<Map<String, dynamic>> uploadMultipart(
    String path, {
    required Map<String, String> fields,
    List<File>? files,
    String fileField = 'photos',
    bool auth = false,
    String method = 'POST',
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final request = http.MultipartRequest(method, uri);

    final token = await _getToken();
    if (auth && token != null) request.headers['Authorization'] = 'Bearer $token';

    request.fields.addAll(fields);

    if (files != null) {
      for (final file in files) {
        print('[UPLOAD] Adding file: ${file.path}, exists: ${file.existsSync()}, size: ${file.lengthSync()}');
        final ext = file.path.split('.').last.toLowerCase();
        final mimeType = ext == 'png' ? 'png' : ext == 'webp' ? 'webp' : 'jpeg';
        request.files.add(await http.MultipartFile.fromPath(
          fileField,
          file.path,
          contentType: MediaType('image', mimeType),
        ));
      }
    }

    print('[UPLOAD] Sending $method $uri with ${request.files.length} files and fields: ${request.fields}');

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    print('[UPLOAD] Response ${response.statusCode}: ${response.body}');
    return jsonDecode(response.body);
  }

  // Save/clear token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<bool> isLoggedIn() async {
    final token = await _getToken();
    return token != null;
  }

}
