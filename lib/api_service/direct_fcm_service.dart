import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

class DirectFcmService {
  static const String _projectId = "smartaig-parents-app";
  static const String _fcmUrl =
      "https://fcm.googleapis.com/v1/projects/$_projectId/messages:send";

  static Future<String?> _getAccessToken() async {
    try {
      final jsonString =
          await rootBundle.loadString('assets/service-account.json');
      final accountCredentials =
          ServiceAccountCredentials.fromJson(jsonString);

      final scopes = [
        'https://www.googleapis.com/auth/firebase.messaging'
      ];

      final authClient = await clientViaServiceAccount(
        accountCredentials,
        scopes,
      );

      final accessToken = authClient.credentials.accessToken.data;
      authClient.close();
      return accessToken;
    } catch (e) {
      if (kDebugMode) {
        print("DirectFcmService _getAccessToken Error: $e");
      }
      return null;
    }
  }

  static Future<bool> sendTopicNotification({
    required String topic,
    required String title,
    required String body,
    Map<String, String>? extraData,
  }) async {
    try {
      final token = await _getAccessToken();
      if (token == null) return false;

      final payload = {
        "message": {
          "topic": topic,
          "notification": {
            "title": title,
            "body": body,
          },
          "data": {
            "title": title,
            "body": body,
            "click_action": "FLUTTER_NOTIFICATION_CLICK",
            if (extraData != null) ...extraData,
          },
          "android": {
            "priority": "high",
            "notification": {
              "channel_id": "high_importance_channel",
              "sound": "default",
              "default_sound": true,
              "default_vibrate_timings": true,
              "notification_priority": "PRIORITY_MAX"
            }
          },
          "apns": {
            "payload": {
              "aps": {
                "alert": {
                  "title": title,
                  "body": body,
                },
                "sound": "default"
              }
            }
          }
        }
      };

      final response = await http.post(
        Uri.parse(_fcmUrl),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(payload),
      );

      if (kDebugMode) {
        print("DirectFcmService Topic ($topic) Code: ${response.statusCode}");
        print("DirectFcmService Response Body: ${response.body}");
      }

      return response.statusCode == 200;
    } catch (e) {
      if (kDebugMode) {
        print("DirectFcmService sendTopicNotification Error: $e");
      }
      return false;
    }
  }
}
