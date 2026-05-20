import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class ItemService {
  static Future<Map<String, dynamic>> getItems({String? type, String? category, String? search, int page = 1, int limit = 20}) async {
    final query = <String, String>{'page': '$page', 'limit': '$limit'};
    if (type != null) query['type'] = type;
    if (category != null) query['category'] = category;
    if (search != null) query['search'] = search;
    return ApiService.get('/items', query: query);
  }

  static Future<Map<String, dynamic>> getItemById(String id) async {
    return ApiService.get('/items/$id');
  }

  static Future<Map<String, dynamic>> getNearby(double lat, double lng, {double radius = 5}) async {
    return ApiService.get('/items/nearby', query: {'lat': '$lat', 'lng': '$lng', 'radius': '$radius'});
  }

  static Future<Map<String, dynamic>> createItem({
    required String type,
    required String name,
    required String description,
    required String category,
    required double latitude,
    required double longitude,
    required String locationName,
    int? reward,
    String? contactPref,
    String? lostDate,
    String? lostTime,
    List<File>? photos,
  }) async {
    final fields = {
      'type': type,
      'name': name,
      'description': description,
      'category': category,
      'latitude': '$latitude',
      'longitude': '$longitude',
      'locationName': locationName,
    };
    if (reward != null) fields['reward'] = '$reward';
    if (contactPref != null) fields['contactPref'] = contactPref;
    if (lostDate != null) fields['lostDate'] = lostDate;
    if (lostTime != null) fields['lostTime'] = lostTime;

    return ApiService.uploadMultipart('/items', fields: fields, files: photos, auth: true);
  }

  static Future<Map<String, dynamic>> getMyItems({String? type}) async {
    final query = <String, String>{};
    if (type != null) query['type'] = type;
    return ApiService.get('/users/items', auth: true, query: query);
  }

  static Future<Map<String, dynamic>> updateItem(String id, Map<String, dynamic> data) async {
    return ApiService.put('/items/$id', body: data, auth: true);
  }

  static Future<Map<String, dynamic>> deleteItem(String id) async {
    final uri = Uri.parse('${ApiService.baseUrl}/items/$id');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    print('[DELETE] Deleting item: $id');
    final response = await http.delete(uri, headers: {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });
    print('[DELETE] Response ${response.statusCode}: ${response.body}');
    return jsonDecode(response.body);
  }
}
