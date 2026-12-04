import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class BackendApiService {
  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:5000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://localhost:5000';
  }

  static Future<void> syncUserAndDevice(User user) async {
    try {
      final idToken = await user.getIdToken(true);
      final fcmToken = await FirebaseMessaging.instance.getToken();
      debugPrint(
        '[API] idToken ada: ${idToken != null}, fcmToken ada: ${fcmToken != null && fcmToken.isNotEmpty}',
      );
      if (idToken == null || fcmToken == null || fcmToken.isEmpty) return;

      final headers = {
        'Authorization': 'Bearer $idToken',
        'Content-Type': 'application/json',
      };

      final loginRes = await http.post(
        Uri.parse('$_baseUrl/api/me/login'),
        headers: headers,
      );
      debugPrint(
        '[API] /api/me/login -> ${loginRes.statusCode}: ${loginRes.body}',
      );

      final deviceRes = await http.post(
        Uri.parse('$_baseUrl/api/me/devices'),
        headers: headers,
        body: jsonEncode({
          'fcm_token': fcmToken,
          'platform': kIsWeb ? 'web' : 'android',
          'device_name': kIsWeb ? 'Web Browser' : 'Pixel_6',
        }),
      );
      debugPrint(
        '[API] /api/me/devices -> ${deviceRes.statusCode}: ${deviceRes.body}',
      );
    } catch (e) {
      debugPrint('[API] Gagal sinkronisasi: $e');
    }
  }
}
