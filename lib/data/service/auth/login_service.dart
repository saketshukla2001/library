import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:library_managment/data/model/auth/login_model.dart';
import 'package:library_managment/utils/app_constant.dart';

class LoginService {
  Future<Map<String, dynamic>> login(String login, String password) async {


    String? fcmToken = await FirebaseMessaging.instance.getToken();

    final url = Uri.parse(AppConstat.login);

    print("========== 🌐 API REQUEST ===========");
    print("URL: $url");
    print("Method: POST");
    print("Headers: {Content-Type: application/json}");
    print("Request Body:");
    print(jsonEncode({
      "login": login,
      "password": password,
      "fcm_token": fcmToken
    }));
    print("FCM TOKEN: $fcmToken");
    print("=====================================\n");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "login": login,
        "password": password,
        "fcm_token": fcmToken
      }),
    );

    print("========== 📩 API RESPONSE ==========");
    print("Status Code: ${response.statusCode}");
    print("Raw Body: ${response.body}");
    print("Headers: ${response.headers}");
    print("=====================================\n");

    dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (e) {
      print("❌ JSON Decode Error: $e");
      return {
        "success": false,
        "message": "Invalid response format from server"
      };
    }

    if (response.statusCode == 200) {
      print("✅ SUCCESS Payload: $data");
      print("👤 Vendor Data: ${data['data']}");
      print("🔑 Token: ${data['token']}");

      return {
        "success": true,
        "message": data["message"],
        "vendor": LoginModel.fromJson(data["data"]),
        "token": data["token"],
      };
    } else {
      print("❌ API Error: $data");

      return {
        "success": false,
        "message": data["message"] ?? "Login failed",
      };
    }
  }
}