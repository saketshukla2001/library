import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';
import 'admin_model.dart';

class AdminService {

  Future<AdminProfileModel?> getAdminProfile() async {
    try {
      final response = await http.get(
        Uri.parse("${AppConstat.adminProfile}"),
        headers: {
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return AdminProfileModel.fromJson(data);
      } else {
        print("Failed to fetch admin profile: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error fetching admin profile: $e");
      return null;
    }
  }
}
