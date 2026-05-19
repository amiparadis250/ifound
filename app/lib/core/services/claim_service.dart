import 'api_service.dart';

class ClaimService {
  static Future<Map<String, dynamic>> createClaim({
    required String itemId,
    required String hiddenDetail,
    String? lastLocation,
    bool rewardConfirmed = false,
  }) async {
    return ApiService.post('/claims', body: {
      'itemId': itemId,
      'hiddenDetail': hiddenDetail,
      if (lastLocation != null) 'lastLocation': lastLocation,
      'rewardConfirmed': rewardConfirmed,
    }, auth: true);
  }

  static Future<Map<String, dynamic>> getMyClaims() async {
    return ApiService.get('/claims/mine', auth: true);
  }

  static Future<Map<String, dynamic>> respondToClaim(String id, String status) async {
    return ApiService.patch('/claims/$id/respond', body: {'status': status}, auth: true);
  }
}
