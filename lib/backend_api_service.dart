import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class BackendApiService {
  // Gunakan 10.0.2.2 untuk Android Emulator mengakses localhost di PC
  static String get _baseUrl {
    if (kIsWeb) return 'http://localhost:5000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000';
    }
    return 'http://localhost:5000';
  }

  static Future<void> syncUserAndDevice(User user) async {
    final idToken = await user.getIdToken();
    final fcmToken = await FirebaseMessaging.instance.getToken();
    if (idToken == null || fcmToken == null || fcmToken.isEmpty) return;

    final headers = {
      'Authorization': 'Bearer $idToken',
      'Content-Type': 'application/json',
    };

    // 1. Daftar / update user di backend
    await http.post(
      Uri.parse('$_baseUrl/api/me/login'),
      headers: headers,
    );

    // 2. Daftarkan FCM token device untuk user yang login
    await http.post(
      Uri.parse('$_baseUrl/api/me/devices'),
      headers: headers,
      body: jsonEncode({
        'fcm_token': fcmToken,
        'platform': kIsWeb ? 'web' : 'android',
        'device_name': kIsWeb ? 'Web Browser' : 'Pixel_6',
      }),
    );
  }
}