import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:library_managment/data/seat_locker/seat_model.dart';
import 'package:library_managment/data/seat_locker/LockerModel.dart';
import 'package:library_managment/utils/app_constant.dart';

class SeatLockerService {
  final box = GetStorage();

  Map<String, String> _headers() {
    final token = box.read('auth_token');

    print("🔐 Auth Token: $token");

    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  /// 🔹 Get Seats by hall_id
  Future<List<SeatModel>> fetchSeats({int? hallId}) async {
    final uri = Uri.parse(AppConstat.seates).replace(
      queryParameters: hallId != null
          ? {
        "hall_id": hallId.toString(),
      }
          : null,
    );

    print("📤 [Fetch Seats API]");
    print("🌍 URL: $uri");
    print("📦 Headers: ${_headers()}");

    final response = await http.get(uri, headers: _headers());

    print("📥 Status Code: ${response.statusCode}");
    print("📥 Raw Response: ${response.body}");

    final res = jsonDecode(response.body);

    if (response.statusCode == 200 && res['success'] == true) {
      print("✅ Seats fetched: ${res['data'].length}");
      return List<SeatModel>.from(
        res['data'].map((e) => SeatModel.fromJson(e)),
      );
    } else {
      print("❌ Seat Fetch Error: ${res['message']}");
      throw Exception(res['message'] ?? "Failed to fetch seats");
    }
  }

  /// 🔹 Get Lockers by hall_id
  Future<List<LockerModel>> fetchLockers({int? hallId}) async {
    final uri = Uri.parse(AppConstat.lockers).replace(
      queryParameters: hallId != null
          ? {
        "hall_id": hallId.toString(),
      }
          : null,
    );

    print("📤 [Fetch Lockers API]");
    print("🌍 URL: $uri");
    print("📦 Headers: ${_headers()}");

    final response = await http.get(uri, headers: _headers());

    print("📥 Status Code: ${response.statusCode}");
    print("📥 Raw Response: ${response.body}");

    final res = jsonDecode(response.body);

    if (response.statusCode == 200 && res['success'] == true) {
      print("✅ Lockers fetched: ${res['data'].length}");
      return List<LockerModel>.from(
        res['data'].map((e) => LockerModel.fromJson(e)),
      );
    } else {
      print("❌ Locker Fetch Error: ${res['message']}");
      throw Exception(res['message'] ?? "Failed to fetch lockers");
    }
  }
}
