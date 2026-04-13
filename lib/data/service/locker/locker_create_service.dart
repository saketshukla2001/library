import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';
import '../../model/locker/locker_model.dart';

class LockerCreateService {
  final Map<String, String> headers = {
    "Content-Type": "application/json",
  };

  Future<List<Locker>> fetchLockers() async {
    final url = Uri.parse(AppConstat.getCreatedLocker);

    try {
      final response = await http.get(url, headers: headers);

      print('🔗 API URL: $url');
      print('📩 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);

        if (body["success"] == true && body["data"] is List) {
          final List dataList = body["data"];
          print('✅ Lockers fetched: ${dataList.length}');
          return dataList.map((e) => Locker.fromJson(e)).toList();
        } else {
          print('⚠️ API returned success=false or invalid data format: $body');
          throw Exception(body["message"] ?? "Invalid response format");
        }
      } else {
        print('❌ Server returned status ${response.statusCode}');
        throw Exception("Failed to fetch lockers (status: ${response.statusCode})");
      }
    } catch (e, stack) {
      print('🚨 Exception while fetching lockers: $e');
      print('🧩 Stack Trace: $stack');
      throw Exception("Error fetching lockers: $e");
    }
  }

  /// Create a new locker
  Future<bool> createLocker({
    required int hallId,
    required String code,
    String status = "vacant",
    List<String>? meta,
  }) async {
    final url = Uri.parse(AppConstat.getCreatedLocker);
    final payload = {
      "hall_id": hallId,
      "code": code,
      "status": status,
      "meta": meta,
    };

    final response =
    await http.post(url, headers: headers, body: jsonEncode(payload));

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      print("Create locker failed: ${response.body}");
      return false;
    }
  }

  /// Delete locker
  Future<bool> deleteLocker(int id) async {
    final url = Uri.parse("${AppConstat.getCreatedLocker}/$id");
    final response = await http.delete(url, headers: headers);
    return response.statusCode == 200 || response.statusCode == 204;
  }
}
