import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> sendCode(String email) async {
    return ApiService.post('/auth/send-code', body: {'email': email});
  }

  static Future<Map<String, dynamic>> verifyCode(String email, String code) async {
    final response = await ApiService.post('/auth/verify-code', body: {'email': email, 'code': code});
    if (response['status'] == 'success') {
      await ApiService.saveToken(response['data']['token']);
    }
    return response;
  }

  static Future<Map<String, dynamic>> getMe() async {
    return ApiService.get('/auth/me', auth: true);
  }

  static Future<void> logout() async {
    await ApiService.clearToken();
  }
}
