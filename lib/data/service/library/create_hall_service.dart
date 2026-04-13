import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';
import '../../model/libraryInfo/create_hall_model.dart';

class CreateHallService {
  final box = GetStorage();

  Future<List<CreateHallModel>> fetchHalls({int timeoutSeconds = 15}) async {
    try {
      final token = box.read("auth_token") ?? box.read('token') ?? '';
      final uri = Uri.parse(AppConstat.hallCreate);

      final response = await http
          .get(
        uri,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      )
          .timeout(Duration(seconds: timeoutSeconds));

      print("🔹 STATUS: ${response.statusCode}");
      print("🔹 RESPONSE: ${response.body}");

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        dynamic payload;
        if (data is Map && data.containsKey('halls')) {
          payload = data['halls'];
        } else if (data is Map && data.containsKey('data')) {
          payload = data['data'];
        } else if (data is Map && data.containsKey('data') == false && data.containsKey('halls') == false) {
          payload = data['data'] ?? data['halls'] ?? data;
        } else {
          payload = data;
        }

        if (payload is List) {
          return payload.map((h) {
            if (h is Map<String, dynamic>) {
              return CreateHallModel.fromJson(h);
            } else if (h is Map) {
              return CreateHallModel.fromJson(Map<String, dynamic>.from(h));
            } else {
              return CreateHallModel.fromJson(Map<String, dynamic>.from(h as Map));
            }
          }).toList();
        } else {
          return [];
        }
      } else {
        print("fetchHalls failed - status: ${response.statusCode}");
        return [];
      }
    } catch (e, st) {
      print("❌ Error in fetchHalls: $e\n$st");
      return [];
    }
  }


  Future<Map<String, dynamic>> createHall({
    required String hallName,
    required int totalSeats,
    int? totalLocker,
    String? lockerPrefix,
    required String type,
    required List<String> facilities,
    int timeoutSeconds = 15,
  }) async {
    try {
      final token = box.read("auth_token") ?? box.read('token') ?? '';
      final url = Uri.parse(AppConstat.hallCreate);

      final Map<String, dynamic> payload = {
        "hall_name": hallName,
        "total_seats": totalSeats,
        "type": type,
        "facilities": facilities, // 🔥 AS-IS
      };

      // 🔥 send locker data only if present
      if (totalLocker != null) {
        payload["total_lockers"] = totalLocker;
      }
      if (lockerPrefix != null && lockerPrefix.isNotEmpty) {
        payload["locker_prefix"] = lockerPrefix;
      }

      // 🔍 REQUEST DEBUG
      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      print("🚀 CREATE HALL API HIT");
      print("🔗 URL: $url");
      print("📦 PAYLOAD:");
      print(jsonEncode(payload));
      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

      final response = await http
          .post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode(payload),
      )
          .timeout(Duration(seconds: timeoutSeconds));

      // 🔍 RESPONSE DEBUG
      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      print("📥 STATUS: ${response.statusCode}");
      print("📄 BODY: ${response.body}");
      print("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "message": data['message'] ?? "Hall created",
          "data": CreateHallModel.fromJson(
            Map<String, dynamic>.from(data['data']),
          ),
        };
      }

      if (response.statusCode == 422) {
        return {
          "success": false,
          "message": "Validation failed",
          "errors": data['errors'],
        };
      }

      return {
        "success": false,
        "message": data['message'] ?? "Something went wrong",
        "raw": data,
      };
    } catch (e, st) {
      print("❌ CREATE HALL ERROR: $e");
      print(st);
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }




  Future<Map<String, dynamic>> updateHall({
    required int id,
    required String hallName,
    required int totalSeats,
    required int totalLocker,
    required String lockerPrefix,
    required String type,
    required List<String> facilities,
    int timeoutSeconds = 15,
  }) async {
    try {
      final token = box.read("auth_token") ?? box.read('token') ?? '';
      final url = Uri.parse("${AppConstat.hallCreate}/$id");

      print("🔁 UPDATE HALL -> URL: $url");
      print("🔁 Payload: hall_name=$hallName, total_seats=$totalSeats, type=$type, facilities=$facilities");
      print("🔑 Token present: ${token}");

      final response = await http
          .post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          if (token.isNotEmpty) "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "hall_name": hallName,
          "total_seats": totalSeats,
          "total_lockers": totalLocker,
          "locker_prefix": lockerPrefix,
          "type": type,
          "facilities": facilities,
        }),
      )
          .timeout(Duration(seconds: timeoutSeconds));

      print("🔹 STATUS: ${response.statusCode}");
      print("🔹 RESPONSE (raw): ${response.body}");
      final contentType = response.headers['content-type'] ?? '';

      if (!contentType.contains('application/json')) {
        return {
          "success": false,
          "message": response.statusCode == 403
              ? "Forbidden (403) — server returned non-JSON response. Check token/permissions/WAF."
              : "Server returned non-JSON response.",
          "statusCode": response.statusCode,
          "rawBody": response.body,
          "headers": response.headers,
        };
      }

      dynamic data;
      try {
        data = jsonDecode(response.body);
      } catch (e) {
        return {
          "success": false,
          "message": "Failed to parse JSON response.",
          "statusCode": response.statusCode,
          "rawBody": response.body,
          "error": e.toString(),
        };
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final payload = (data is Map && (data['data'] != null || data['hall'] != null))
            ? (data['data'] ?? data['hall'])
            : data;

        dynamic parsedData;
        if (payload is Map<String, dynamic>) {
          try {
            parsedData = CreateHallModel.fromJson(Map<String, dynamic>.from(payload));
          } catch (e) {
            parsedData = payload;
          }
        } else {
          parsedData = payload;
        }

        return {
          "success": true,
          "message": data['message'] ?? "Hall updated successfully.",
          "statusCode": response.statusCode,
          "data": parsedData,
          "raw": data,
        };
      }

      if (response.statusCode == 422) {
        return {
          "success": false,
          "message": data['message'] ?? "Validation failed.",
          "statusCode": response.statusCode,
          "errors": data['errors'] ?? data,
          "raw": data,
        };
      }

      return {
        "success": false,
        "message": data['message'] ?? "Update failed.",
        "statusCode": response.statusCode,
        "raw": data,
        "headers": response.headers,
      };
    } catch (e, st) {
      print("❌ Error in updateHall: $e\n$st");
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }

}
