import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../../utils/app_constant.dart';
import '../../model/locker/locker_assignment_model.dart';



class LockerService {
  final box = GetStorage();

  /// Fetch assignments (paginated). Returns list of LockerAssignmentModel.
  Future<List<LockerAssignmentModel>> fetchAssignments({
    int page = 1,
    String? search,
  }) async {
    final token = box.read("auth_token") ?? "";
    final vendorRaw = box.read("vendor_id");

    final base = "${AppConstat.baseUrl}/api/v1/lockers/assignments";

    String? vendorId;
    if (vendorRaw != null) {
      vendorId = vendorRaw.toString().trim();
      if (vendorId.isEmpty) vendorId = null;
    }

    final params = <String, String>{
      'page': page.toString(),
      if (vendorId != null) 'vendor_id': vendorId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    final uri = Uri.parse(base).replace(queryParameters: params.isNotEmpty ? params : null);

    print("🔁 GET $uri");
    final resp = await http.get(uri, headers: {
      "Accept": "application/json",
      if (token.isNotEmpty) "Authorization": "Bearer $token",
    }).timeout(const Duration(seconds: 20));

    print("📥 ${resp.statusCode} => ${resp.body}");
    if (resp.statusCode != 200) {
      throw Exception("Failed to fetch assignments (${resp.statusCode})");
    }

    final j = jsonDecode(resp.body);
    final items = <LockerAssignmentModel>[];

    try {
      dynamic data = j['data'];
      if (data != null && data is Map && data['data'] is List) {
        final list = data['data'] as List;
        for (var item in list) {
          try {
            final map = Map<String, dynamic>.from(item);
            items.add(LockerAssignmentModel.fromJson(map));
          } catch (e) {
            print("⚠️ skip assignment parse: $e");
          }
        }
      } else {
        print("⚠️ Unexpected fetchAssignments shape: ${j}");
      }
    } catch (e) {
      print("❌ Error parsing fetchAssignments: $e");
    }
    return items;
  }



  /// returns parsed response map
  Future<Map<String, dynamic>> assignLocker({
    required int studentId,
    required int hallId,
    required int lockerId,
    required String planName,
    required String startDate,
    required String endDate,
    required double fee,
    required String paymentStatus,
    String? notes,
    required String vendorId,
  }) async {
    final token = box.read("auth_token") ?? "";
    final uri = Uri.parse("${AppConstat.baseUrl}/api/v1/lockers/assign");

    final body = {
      "student_id": studentId,
      "hall_id": hallId,
      "locker_id": lockerId,
      "plan_name": planName,
      "start_date": startDate,
      "end_date": endDate,
      "fee": fee,
      "payment_status": paymentStatus,
      "notes": notes ?? "",
      "vendor_id": vendorId ?? ""
    };

    print("📤 POST $uri");
    print("📦 Body: ${jsonEncode(body)}");

    final resp = await http.post(uri,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          if (token.isNotEmpty) "Authorization": "Bearer $token",
        },
        body: jsonEncode(body)).timeout(const Duration(seconds: 20));

    print("📥 ${resp.statusCode} => ${resp.body}");

    final decoded = jsonDecode(resp.body);
    return Map<String, dynamic>.from(decoded);
  }



  /// Renew assignment
  Future<LockerAssignmentModel> renewAssignment({
    required int assignmentId,
    required String endDateIso,
  }) async {
    final token = box.read("auth_token") ?? "";
    final uri = Uri.parse("${AppConstat.baseUrl}/api/v1/lockers/assignments/$assignmentId/renew");

    print("🔁 PUT $uri");
    print("📦 Body: ${jsonEncode({'end_date': endDateIso})}");

    final resp = await http.put(uri,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          if (token.isNotEmpty) "Authorization": "Bearer $token",
        },
        body: jsonEncode({"end_date": endDateIso})).timeout(const Duration(seconds: 20));

    print("📥 ${resp.statusCode} => ${resp.body}");

    final decoded = jsonDecode(resp.body);
    if (resp.statusCode == 200 && decoded is Map && decoded['data'] is Map) {
      return LockerAssignmentModel.fromJson(Map<String, dynamic>.from(decoded['data']));
    } else {
      throw Exception("Failed to renew assignment: ${resp.body}");
    }
  }
}
