import 'api_service.dart';

class NotificationService {
  static Future<Map<String, dynamic>> getNotifications() async {
    return ApiService.get('/notifications', auth: true);
  }

  static Future<Map<String, dynamic>> markAsRead(String id) async {
    return ApiService.patch('/notifications/$id/read', auth: true);
  }

  static Future<Map<String, dynamic>> markAllRead() async {
    return ApiService.patch('/notifications/read-all', auth: true);
  }

  static Future<Map<String, dynamic>> registerFcmToken(String token) async {
    return ApiService.post('/notifications/fcm-token', body: {'fcmToken': token}, auth: true);
  }
}
