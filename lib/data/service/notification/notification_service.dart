import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../../utils/app_constant.dart';

class NotificationService {
  final GetStorage _storage = GetStorage();

  /// ✅ Fetch notifications (SIMPLE LIST)
  Future<Map<String, dynamic>> fetchNotifications({
    int page = 1,
    int perPage = 20,
  }) async {
    final token = _storage.read<String>('auth_token');
    final uri =
    Uri.parse("${AppConstat.notification}?page=$page&per_page=$perPage");

    print("📡 [GET] $uri");

    try {
      final res = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      print("📥 Response (${res.statusCode}): ${res.body}");

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        /// 🔥 IMPORTANT FIX
        final List list =
        decoded['data'] is List ? decoded['data'] : <dynamic>[];

        return {
          "success": true,
          "data": list, // ✅ ONLY LIST
        };
      }

      return {
        "success": false,
        "message": "Failed with status ${res.statusCode}",
      };
    } catch (e) {
      print("🚨 fetchNotifications exception: $e");
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  /// ✅ Mark as read
  Future<Map<String, dynamic>> markAsRead(int id) async {
    final token = _storage.read<String>('auth_token');
    final uri = Uri.parse("${AppConstat.notification}/$id/read");

    try {
      final res = await http.post(uri, headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      });

      return {
        "success": res.statusCode == 200,
      };
    } catch (e) {
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

  /// ✅ Delete notification
  Future<Map<String, dynamic>> deleteNotification(int id) async {
    final token = _storage.read('auth_token')?.toString();
    final uri = Uri.parse("${AppConstat.notification}/$id");

    print("🗑️ DELETE NOTIFICATION START");
    print("👉 ID: $id");
    print("🔗 URL: $uri");
    print("🔑 TOKEN: $token");

    try {
      final res = await http.post(
        uri,
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      print("📡 STATUS CODE: ${res.statusCode}");
      print("📥 RESPONSE BODY: ${res.body}");

      return {
        "success": res.statusCode == 200,
        "statusCode": res.statusCode,
        "response": res.body,
      };
    } catch (e, stack) {
      print("❌ DELETE ERROR: $e");
      print("📛 STACK: $stack");

      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }
}
