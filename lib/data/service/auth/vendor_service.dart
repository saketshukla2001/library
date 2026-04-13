import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';

import '../../model/auth/vendor_model.dart';

class VendorService {
  final box = GetStorage();

  /// ================= REGISTER VENDOR =================
  Future<Map<String, dynamic>> registerVendor(Map<String, dynamic> body) async {
    try {
      final url = Uri.parse(AppConstat.signup);

      /// 🔔 Get FCM Token
      String? fcmToken = await FirebaseMessaging.instance.getToken();

      /// Add token in request body
      body["fcm_token"] = fcmToken;

      print("🌍 [REGISTER] API => $url");
      print("📤 [REGISTER] BODY => $body");
      print("🔔 FCM TOKEN => $fcmToken");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      );

      print("📥 [REGISTER] STATUS => ${response.statusCode}");
      print("📥 [REGISTER] RESPONSE => ${response.body}");

      final res = jsonDecode(response.body);

      /// ✅ SUCCESS
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (res['token'] != null) {
          await box.write('auth_token', res['token']);
          print("🔐 TOKEN SAVED");
        }

        return {
          "success": true,
          "data": res,
        };
      }

      /// ⚠️ VALIDATION ERROR
      if (response.statusCode == 422) {
        print("⚠️ VALIDATION ERRORS => ${res['errors']}");

        String errorMessage = "";

        if (res['errors'] is Map) {
          final Map<String, dynamic> errors =
          Map<String, dynamic>.from(res['errors']);

          errors.forEach((key, value) {
            if (value is List && value.isNotEmpty) {
              errorMessage += "${value.first}\n";
            }
          });
        }

        errorMessage = errorMessage.trim().isNotEmpty
            ? errorMessage.trim()
            : (res['message'] ?? "Validation failed");

        return {
          "success": false,
          "message": errorMessage,
        };
      }

      /// ❌ OTHER ERRORS
      return {
        "success": false,
        "message": res['message'] ?? "Something went wrong",
      };
    } catch (e) {
      print("💥 [REGISTER] EXCEPTION => $e");

      return {
        "success": false,
        "message": "Something went wrong. Please try again.",
      };
    }
  }

  /// ================= UPDATE VENDOR =================
  Future<Map<String, dynamic>> updateVendor({
    String? fullName,
    String? mobileNumber,
    String? email,
    String? status,
  }) async {
    try {
      final token = box.read('auth_token');
      if (token == null || token.isEmpty) {
        return {"success": false, "message": "Token not found"};
      }

      final url = Uri.parse(AppConstat.vendorUpdate);

      final Map<String, dynamic> body = {};
      void add(String key, dynamic value) {
        if (value != null && value.toString().trim().isNotEmpty) {
          body[key] = value;
        }
      }

      add("vendor_name", fullName);
      add("phone_number", mobileNumber);
      add("email", email);
      add("status", status);

      print("📤 [UPDATE] BODY => $body");

      final response = await http.put(
        url,
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(body),
      );

      final res = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": res['message'],
          "data": res['data'],
        };
      }

      if (response.statusCode == 422) {
        return {
          "success": false,
          "message": res['message'],
          "errors": res['errors'],
        };
      }

      return {
        "success": false,
        "message": res['message'] ?? "Update failed",
      };
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  /// ================= GET PROFILE =================
  Future<VendorModel?> getVendorProfileByToken() async {
    try {
      final token = box.read('auth_token');
      if (token == null || token.isEmpty) return null;

      final url = Uri.parse(AppConstat.myVendor);

      final response = await http.get(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return VendorModel.fromJson(data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
