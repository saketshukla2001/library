import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';
import '../../model/plan/plan_model.dart';

class PlanService {
  final box = GetStorage();


  /// save plan

  Future<PlanResponse> createPlan(PlanRequest planRequest) async {
    final url = Uri.parse(AppConstat.plan);

    final token = box.read("auth_token");

    final requestBody = jsonEncode(planRequest.toJson());
    print("📤 Sending POST $url");
    print("🔑 Token: $token");
    print("📦 Request Body: $requestBody");

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
      body: requestBody,
    );

    print("📥 Response Status: ${response.statusCode}");
    print("📥 Response Body: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      return PlanResponse.fromJson(jsonDecode(response.body));
    } else {
      print("Error: ${response.body}");
      throw Exception("Failed to save plan: ${response.body}");
    }
  }

  /// get plan

  Future<PlanResponse?> fetchPlans() async {

    final token = box.read("auth_token");

    try {
      final response = await http.get(
          Uri.parse(AppConstat.plan),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        }

      );

      print("DATA: ${response.body}");
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("data : $data");
        return PlanResponse.fromJson(data);
      } else {
        print('Failed to load plans: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching plans: $e');
    }
    return null;
  }

  /// plan update

  Future<PlanResponse> updatePlan(int id, PlanRequest planRequest) async {
    final url = Uri.parse("${AppConstat.plan}/$id");
    final token = box.read("auth_token");

    final requestBody = jsonEncode(planRequest.toJson());
    print("📤 Sending UPDATE $url");
    print("🔑 Token: ${token != null ? 'present' : 'missing'}");
    print("📦 Request Body: $requestBody");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          if (token != null) "Authorization": "Bearer $token",
        },
        body: requestBody,
      );

      print("📥 Response Status: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        return PlanResponse.fromJson(decoded);
      } else {
        try {
          final err = jsonDecode(response.body);
          final msg = err['message'] ?? response.body;
          print("🔴 Update failed: $msg");
          throw Exception("Failed to update plan: $msg");
        } catch (_) {
          print("🔴 Update failed (non-JSON): ${response.body}");
          throw Exception("Failed to update plan: ${response.statusCode}");
        }
      }
    } catch (e, st) {
      print("❌ Exception in updatePlan: $e\n$st");
      rethrow;
    }
  }
}
