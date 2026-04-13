import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';
import '../../model/dashboard/dashboard_model.dart';

class DashboardService {
  final _storage = GetStorage();

  Future<DashboardData> fetchDashboard() async {
    final token = _storage.read('auth_token');
    final url = Uri.parse(AppConstat.dashboard);

    print("📡 API CALL => $url");
    print("🔑 TOKEN => $token");

    final response = await http.get(
      url,
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      },
    );

    print("📥 STATUS CODE => ${response.statusCode}");
    print("📦 RESPONSE => ${response.body}");

    if (response.statusCode == 200) {
      return DashboardData.fromJson(json.decode(response.body));
    } else {
      throw Exception("Error: ${response.body}");
    }
  }
}
