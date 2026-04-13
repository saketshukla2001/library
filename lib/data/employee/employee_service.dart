import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:library_managment/utils/app_constant.dart';

class EmployeeService {
  static final GetStorage _box = GetStorage();

  static Map<String, String> get headers {
    final token = _box.read('auth_token');

    debugPrint('🔐 TOKEN: ${token != null ? '***${token.toString().substring(token.length - 6)}' : 'NULL'}');

    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  /// 🔹 GET Employees
  static Future<http.Response> getEmployees() async {
    final url = AppConstat.employee;

    debugPrint('📡 GET EMPLOYEES');
    debugPrint('➡️ URL: $url');
    debugPrint('➡️ HEADERS: $headers');

    final response = await http.get(
      Uri.parse(url),
      headers: headers,
    );

    debugPrint('✅ STATUS: ${response.statusCode}');
    debugPrint('📥 RESPONSE: ${response.body}');

    return response;
  }

  /// 🔹 CREATE Employee
  static Future<http.Response> createEmployee(
      Map<String, dynamic> body) async {
    final url = AppConstat.employee;

    debugPrint('📡 CREATE EMPLOYEE');
    debugPrint('➡️ URL: $url');
    debugPrint('➡️ HEADERS: $headers');
    debugPrint('📤 PAYLOAD: ${jsonEncode(body)}');

    final response = await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );

    debugPrint('✅ STATUS: ${response.statusCode}');
    debugPrint('📥 RESPONSE: ${response.body}');

    return response;
  }

  /// 🔹 UPDATE Employee
  static Future<http.Response> updateEmployee(
      int id, Map<String, dynamic> body) async {
    final url = '${AppConstat.employee}/employees-edit/$id';

    debugPrint('📡 UPDATE EMPLOYEE');
    debugPrint('➡️ URL: $url');
    debugPrint('➡️ HEADERS: $headers');
    debugPrint('📤 PAYLOAD: ${jsonEncode(body)}');

    final response = await http.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );

    debugPrint('✅ STATUS: ${response.statusCode}');
    debugPrint('📥 RESPONSE: ${response.body}');

    return response;
  }

  /// 🔹 DELETE Employee
  static Future<http.Response> deleteEmployee(int id) async {
    final url = '${AppConstat.employee}/$id';

    debugPrint('📡 DELETE EMPLOYEE');
    debugPrint('➡️ URL: $url');
    debugPrint('➡️ HEADERS: $headers');

    final response = await http.post(
      Uri.parse(url),
      headers: headers,
    );

    debugPrint('✅ STATUS: ${response.statusCode}');
    debugPrint('📥 RESPONSE: ${response.body}');

    return response;
  }
}
