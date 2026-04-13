import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';
import '../../../screen/auth/login_screen.dart';
import '../../model/status/completion_status_model.dart';

class CompletionStatusService {
  final box = GetStorage();

  Future<CompletionStatusModel?> fetchCompletionStatus() async {
    try {
      final token = box.read("auth_token");

      if (token == null) {
        _logoutAndRedirect();
        return null;
      }

      final response = await http.get(
        Uri.parse(AppConstat.status),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("📥 API Raw Data: $data");
        return CompletionStatusModel.fromJson(data);
      }

      // 🔴 401 HANDLING
      if (response.statusCode == 401) {
        print("🔒 Unauthorized – Redirecting to Login");
        _logoutAndRedirect();
        return null;
      }

      print('❌ Error: ${response.statusCode}, Body: ${response.body}');
      throw Exception('Failed to load completion status');

    } catch (e) {
      print('⚠️ Exception: $e');
      return null;
    }
  }

  void _logoutAndRedirect() {
    box.erase();
    Get.offAll(() => LoginScreen());
  }
}
