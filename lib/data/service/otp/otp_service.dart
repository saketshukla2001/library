import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:async';

class OtpService {


  static Future<Map<String, dynamic>> sendOtp({
    required String mobile,
    required String authKey,
    required String templateId,
    int otpExpiryMinutes = 5,
  }) async {

    var normalized = _normalizeMobile(mobile);

    final uri = Uri.parse(
      "https://control.msg91.com/api/v5/otp"
          "?otp_expiry=$otpExpiryMinutes"
          "&template_id=$templateId"
          "&mobile=$normalized"
          "&authkey=$authKey"
          "&realTimeResponse=1",
    );

    print("📤 SEND OTP PAYLOAD 👉");
    print("URL: $uri");
    print("Mobile: $normalized");
    print("Template: $templateId");
    print("AuthKey: $authKey\n");

    try {
      final resp = await http.get(uri).timeout(const Duration(seconds: 20));

      print("📥 SEND OTP RESPONSE 👇");
      print("Status Code: ${resp.statusCode}");
      print("Body: ${resp.body}\n");

      final raw = resp.body ?? '';
      dynamic parsed;
      String? otpFromResponse;

      try {
        parsed = json.decode(raw);
        if (parsed is Map) {
          if (parsed.containsKey('otp')) {
            otpFromResponse = parsed['otp']?.toString();
          } else if (parsed.containsKey('message') &&
              parsed['message'] is Map &&
              parsed['message'].containsKey('otp')) {
            otpFromResponse = parsed['message']['otp']?.toString();
          }
        }
      } catch (_) {}

      return {
        "success": resp.statusCode == 200,
        "statusCode": resp.statusCode,
        "rawBody": raw,
        "body": parsed ?? raw,
        "otpIfPresent": otpFromResponse,
      };

    } catch (e) {
      print("🔥 SEND OTP EXCEPTION: $e");
      return {"success": false, "statusCode": -1, "error": e.toString()};
    }
  }


  static Future<Map<String, dynamic>> verifyOtp({
    required String mobile,
    required String otp,
    required String authKey,
  }) async {

    var normalized = _normalizeMobile(mobile);

    final uri = Uri.parse(
      "https://control.msg91.com/api/v5/otp/verify"
          "?otp=${Uri.encodeComponent(otp)}"
          "&mobile=$normalized",
    );

    print("📤 VERIFY OTP PAYLOAD 👉");
    print("URL: $uri");
    print("Mobile: $normalized");
    print("OTP: $otp");
    print("AuthKey: $authKey\n");

    try {
      final headers = {
        "authkey": authKey,
        "Accept": "application/json",
      };

      final resp = await http.get(uri, headers: headers).timeout(const Duration(seconds: 20));

      print("📥 VERIFY OTP RESPONSE 👇");
      print("Status Code: ${resp.statusCode}");
      print("Body: ${resp.body}\n");

      final raw = resp.body ?? '';
      dynamic parsed;

      try {
        parsed = json.decode(raw);
      } catch (_) {}

      return {
        "success": resp.statusCode == 200,
        "statusCode": resp.statusCode,
        "rawBody": raw,
        "body": parsed ?? raw,
      };

    } catch (e) {
      print("🔥 VERIFY OTP EXCEPTION: $e");
      return {"success": false, "statusCode": -1, "error": e.toString()};
    }
  }


  static String _normalizeMobile(String mobile) {
    var normalized = mobile.trim();
    if (normalized.startsWith('+')) normalized = normalized.substring(1);
    normalized = normalized.replaceAll(RegExp(r'[^0-9]'), '');
    return normalized;
  }
}
