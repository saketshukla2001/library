import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';

import 'model.dart';

class LocationService {

  /// ================= GET STATES =================
  Future<List<StateModel>> getStates() async {
    try {
      final url = Uri.parse(AppConstat.states);

      print("🌍 [STATES] API => $url");

      final response = await http.get(url);

      print("📥 [STATES] STATUS => ${response.statusCode}");
      print("📥 [STATES] BODY => ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final list = (data['data'] as List)
            .map((e) => StateModel.fromJson(e))
            .toList();

        print("✅ [STATES] COUNT => ${list.length}");
        return list;
      } else {
        print("❌ [STATES] ERROR => ${data['message']}");
        throw Exception(data['message'] ?? "Failed to load states");
      }
    } catch (e) {
      print("💥 [STATES] EXCEPTION => $e");
      rethrow;
    }
  }

  /// ================= GET CITIES =================
  Future<List<CityModel>> getCitiesByState(int stateId) async {
    try {
      final url = Uri.parse("${AppConstat.city}?state_id=$stateId");

      print("🌍 [CITIES] API => $url");

      final response = await http.get(url);

      print("📥 [CITIES] STATUS => ${response.statusCode}");
      print("📥 [CITIES] BODY => ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final list = (data['data'] as List)
            .map((e) => CityModel.fromJson(e))
            .toList();

        print("✅ [CITIES] STATE_ID => $stateId");
        print("✅ [CITIES] COUNT => ${list.length}");

        return list;
      } else {
        print("❌ [CITIES] ERROR => ${data['message']}");
        throw Exception(data['message'] ?? "Failed to load cities");
      }
    } catch (e) {
      print("💥 [CITIES] EXCEPTION => $e");
      rethrow;
    }
  }
}
