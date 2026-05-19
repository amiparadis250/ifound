import 'api_service.dart';

class MessageService {
  static Future<Map<String, dynamic>> getConversations() async {
    return ApiService.get('/messages/conversations', auth: true);
  }

  static Future<Map<String, dynamic>> getMessages(String partnerId) async {
    return ApiService.get('/messages/$partnerId', auth: true);
  }

  static Future<Map<String, dynamic>> sendMessage(String receiverId, String content) async {
    return ApiService.post('/messages', body: {'receiverId': receiverId, 'content': content}, auth: true);
  }
}
