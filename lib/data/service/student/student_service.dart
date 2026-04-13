import 'dart:convert';
import 'dart:io';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:library_managment/utils/app_constant.dart';
import '../../model/student/student_model.dart';

class StudentService {
  final _storage = GetStorage();

  /// ---------- helpers ----------
  Map<String, dynamic>? _pickStudentMap(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      if (decoded['data'] is Map) {
        return Map<String, dynamic>.from(decoded['data'] as Map);
      }
      if (decoded['student'] is Map) {
        return Map<String, dynamic>.from(decoded['student'] as Map);
      }
    }
    return null;
  }

  /// ---------- CREATE ----------
  Future<Map<String, dynamic>> createStudent({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String gender,
    required String enrollmentDate,
    required String expiryDate,
    required String totalAmount,
    required String paidAmount,
    required String paymentStatus,
    required String hallId,
    required String seatId,
    String? lockerId,
    required String idName,
    required String subscriptionName,
    required String vendorId,
    File? profileImage,
    File? idImage,
  }) async {
    try {
      print("🚀 ================= CREATE STUDENT API START =================");

      final token = _storage.read<String>("auth_token");
      if (token == null) {
        print("❌ AUTH TOKEN NOT FOUND");
        return {"success": false, "message": "No token found!"};
      }

      final uri = Uri.parse(AppConstat.studentCreate);
      print("🌐 API URL: $uri");

      final request = http.MultipartRequest('POST', uri)
        ..headers.addAll({
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        })
        ..fields.addAll({
          "name": name,
          "vendor_id": vendorId,
          "email": email,
          "phone": phone,
          "address": address,
          "gender": gender,
          "enrollment_date": enrollmentDate,
          "expiry_date": expiryDate,
          "total_amount": totalAmount,
          "paid_amount": paidAmount,
          "payment_status": paymentStatus,
          "hall_id": hallId,
          "seat_id": seatId,
          "id_name": idName,
          "subscription_name": subscriptionName,
        });

      if (lockerId != null && lockerId.toString().isNotEmpty) {
        request.fields["locker_id"] = lockerId.toString();
      }

      print("🧾 HEADERS:");
      request.headers.forEach((k, v) => print("   $k : $v"));

      print("📦 FIELDS:");
      request.fields.forEach((k, v) => print("   $k : $v"));

      if (profileImage != null) {
        print("📎 Profile Image Path: ${profileImage.path}");
        request.files.add(
          await http.MultipartFile.fromPath(
            'profile_image',
            profileImage.path,
          ),
        );
      } else {
        print("📎 Profile Image: NOT PROVIDED");
      }

      if (idImage != null) {
        print("📎 ID Image Path: ${idImage.path}");
        request.files.add(
          await http.MultipartFile.fromPath(
            'id_image',
            idImage.path,
          ),
        );
      } else {
        print("📎 ID Image: NOT PROVIDED");
      }

      print("📤 SENDING REQUEST...");
      final response = await request.send();

      print("📥 RESPONSE STATUS: ${response.statusCode}");
      final responseBody = await response.stream.bytesToString();
      print("📥 RESPONSE BODY:\n$responseBody");

      final decoded = jsonDecode(responseBody);

      // 🔍 RESPONSE INSPECTION
      if (decoded is Map) {
        print("🔑 RESPONSE KEYS: ${decoded.keys.toList()}");

        if (decoded["data"] != null && decoded["data"] is Map) {
          final data = decoded["data"];
          print("📋 DATA KEYS: ${(data as Map).keys.toList()}");
          print("🆔 Student ID: ${data['id']}");
          print("🏢 vendor_id: ${data['vendor_id']}");
          print("💺 seat_id: ${data['seat_id']}");
          print("🧳 locker_id: ${data['locker_id']}");
        }
      }

      // ---------------- RESPONSE HANDLING ----------------
      if (response.statusCode == 200 || response.statusCode == 201) {
        final obj = _pickStudentMap(decoded);

        if (obj != null) {
          final createdId = obj['id'];
          if (createdId != null) {
            print("✅ STUDENT CREATED SUCCESSFULLY");
            print("🆔 CREATED STUDENT ID: $createdId");
            print("🔍 VERIFYING STUDENT VIA GET...");
            await verifyStudent(createdId.toString());
          }

          print("🏁 ================= CREATE STUDENT API END =================");

          return {
            "success": true,
            "message":
            (decoded["message"] ?? "Student added successfully!").toString(),
            "data": StudentModel.fromJson(obj),
          };
        }

        return {"success": false, "message": "Malformed success response."};
      }

      // 🔴 VALIDATION ERROR
      if (response.statusCode == 422) {
        print("⚠️ VALIDATION ERROR");
        if (decoded is Map && decoded["errors"] is Map<String, dynamic>) {
          final allErrors = (decoded["errors"] as Map<String, dynamic>)
              .values
              .expand((e) => e as Iterable)
              .join("\n");
          print("❌ ERRORS:\n$allErrors");
          return {"success": false, "message": allErrors};
        }
      }

      print("❌ UNEXPECTED ERROR");
      return {
        "success": false,
        "message": (decoded["message"] ??
            "Unexpected Error: ${response.statusCode}")
            .toString()
      };
    } catch (e, stack) {
      print("💥 EXCEPTION IN CREATE STUDENT");
      print("❌ ERROR: $e");
      print("📛 STACKTRACE:\n$stack");
      return {"success": false, "message": e.toString()};
    }
  }



  /// ---------- LIST ----------
  Future<List<StudentModel>> fetchAllStudents({int page = 1}) async {
    try {
      final token = _storage.read<String>('auth_token');
      final vendorId = _storage.read<String>('vendor_id');

      final uri = Uri.parse(
        "${AppConstat.student}?vendor_id=$vendorId&page=$page",
      );

      final resp = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("📡 URL: $uri");
      print("📥 Response: ${resp.body}");

      if (resp.statusCode == 200) {
        final decoded = json.decode(resp.body);

        if (decoded is List) {
          return decoded
              .map((e) => StudentModel.fromJson(e))
              .toList();
        }

        if (decoded is Map && decoded['data'] is List) {
          return (decoded['data'] as List)
              .map((e) => StudentModel.fromJson(e))
              .toList();
        }
      }

      return [];
    } catch (e) {
      print("❌ Error: $e");
      return [];
    }
  }

  /// ---------- GET BY ID ----------
  Future<StudentModel?> fetchStudentById(int id) async {
    try {
      final token = _storage.read<String>('auth_token');
      print("🔑 Token: $token");

      final resp = await http.get(
        Uri.parse("${AppConstat.student}/$id"),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("📡 GET => ${resp.request?.url}");
      print("📥 Response: ${resp.body}");

      if (resp.statusCode == 200) {
        final decoded = json.decode(resp.body);
        final obj = _pickStudentMap(decoded);
        if (obj != null) return StudentModel.fromJson(obj);
      }
      return null;
    } catch (e) {
      print("❌ Error fetching student by ID: $e");
      return null;
    }
  }

  /// ---------- UPDATE (PUT override) ----------
  Future<Map<String, dynamic>> updateStudent({
    required int id,
    required String name,
    required String email,
    required String phone,
    required String address,
    required String gender,
    required String enrollmentDate,
    required String expiryDate,
    required String totalAmount,
    required String paidAmount,
    required String paymentStatus,
    required String hallId,
    required String seat,
    required String lockerId,
    required String idName,
    required String subscriptionName,
    File? profileImage,
    File? idImage,
  }) async {
    try {
      final token = _storage.read<String>("auth_token");
      if (token == null) {
        return {"success": false, "message": "No token found!"};
      }

      final url = Uri.parse("${AppConstat.student}/$id");

      final request = http.MultipartRequest('POST', url)
        ..headers.addAll({
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        })
        ..fields['_method'] = "PUT"
        ..fields.addAll({
          "name": name,
          "email": email,
          "phone": phone,
          "address": address,
          "gender": gender,
          "enrollment_date": enrollmentDate,
          "expiry_date": expiryDate,
          "total_amount": totalAmount,
          "paid_amount": paidAmount,
          "payment_status": paymentStatus,
          "hall_id": hallId,
          "seat_id": seat,
          "locker_id": lockerId,
          "id_name": idName,
          "subscription_name": subscriptionName,
        });

      if (profileImage != null) {
        request.files.add(await http.MultipartFile.fromPath('profile_image', profileImage.path));
      }
      if (idImage != null) {
        request.files.add(await http.MultipartFile.fromPath('id_image', idImage.path));
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print("📤 PUT => $url");
      print("📥 Response: $responseBody");



      final decoded = jsonDecode(responseBody);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final obj = _pickStudentMap(decoded);
        if (obj != null) {
          return {
            "success": true,
            "message": (decoded["message"] ?? "Updated successfully!").toString(),
            "data": StudentModel.fromJson(obj),
          };
        }
        return {"success": false, "message": "Malformed success response."};
      } else if (response.statusCode == 422) {
        if (decoded is Map && decoded["errors"] is Map<String, dynamic>) {
          final allErrors = (decoded["errors"] as Map<String, dynamic>)
              .values
              .expand((e) => e as Iterable)
              .join("\n");
          return {"success": false, "message": allErrors};
        }
        return {"success": false, "message": (decoded["message"] ?? "Validation error occurred.").toString()};
      } else {
        return {"success": false, "message": (decoded["message"] ?? "Update failed!").toString()};
      }
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }



  /// verify student
  Future<void> verifyStudent(String id) async {
    try {
      final token = _storage.read<String>("auth_token");
      if (token == null) {
        print("🔒 verifyStudent: no token");
        return;
      }

      final uri = Uri.parse("${AppConstat.studentCreate}/$id"); // e.g. /students/{id}
      final resp = await http.get(uri, headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      });


      try {
        final decoded = jsonDecode(resp.body);
       // print("🔑 GET Response Keys: ${decoded.keys.toList()}");
        if (decoded is Map && decoded['data'] != null) {
          // print("📋 GET Data Keys: ${(decoded['data'] as Map).keys.toList()}");
          // print("🧾 GET vendor_id: ${decoded['data']['vendor_id']}");
          // print("🏢 GET vendor relation: ${decoded['data']['vendor']}");
        }
      } catch (e) {
        print("❗ Error decoding GET response: $e");
      }
    } catch (e) {
      print("❌ verifyStudent error: $e");
    }
  }

  /// exiry update
  Future<Map<String, dynamic>> updateStudentExpiry({
    required int id,
    required String expiryDate,
  }) async {
    try {
      final token = _storage.read<String>("auth_token");
      if (token == null) {
        return {"success": false, "message": "No token found!"};
      }

      final url = Uri.parse("${AppConstat.student}/$id");

      final resp = await http.post(
        url,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
        body: {
          "_method": "PUT",
          "expiry_date": expiryDate,
        },
      );

      print("📤 UPDATE EXPIRY => $url");
      print("📥 Response: ${resp.body}");

      final decoded = jsonDecode(resp.body);

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        final obj = _pickStudentMap(decoded);
        return {
          "success": true,
          "message": (decoded["message"] ?? "Expiry updated successfully!").toString(),
          "data": obj != null ? StudentModel.fromJson(obj) : null,
        };
      } else if (resp.statusCode == 422) {
        if (decoded is Map && decoded["errors"] is Map<String, dynamic>) {
          final allErrors = (decoded["errors"] as Map<String, dynamic>)
              .values
              .expand((e) => e as Iterable)
              .join("\n");
          return {"success": false, "message": allErrors};
        }
        return {
          "success": false,
          "message": (decoded["message"] ?? "Validation error occurred.").toString(),
        };
      } else {
        return {
          "success": false,
          "message": (decoded["message"] ?? "Update failed!").toString(),
        };
      }
    } catch (e) {
      print("❌ Exception in updateStudentExpiry: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  Future<Map<String, dynamic>> assignLockerToStudent({
    required int studentId,
    required int lockerId,
    required String vendorId,
  }) async {
    try {
      print("🚀 ================= ASSIGN LOCKER API START =================");

      final token = _storage.read<String>("auth_token");
      if (token == null) {
        return {"success": false, "message": "No token found!"};
      }

      final uri = Uri.parse("${AppConstat.student}/$studentId");

      print("🌐 API URL: $uri");
      print("🧾 Student ID: $studentId");
      print("🧳 Locker ID: $lockerId");
      print("🏢 Vendor ID: $vendorId");

      final request = http.MultipartRequest('POST', uri)
        ..headers.addAll({
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        })
        ..fields['_method'] = "PUT"
        ..fields.addAll({
          "locker_id": lockerId.toString(),
          "vendor_id": vendorId,
        });

      print("📤 SENDING ASSIGN LOCKER REQUEST...");
      request.fields.forEach((k, v) => print("   $k : $v"));

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print("📥 RESPONSE STATUS: ${response.statusCode}");
      print("📥 RESPONSE BODY:\n$responseBody");

      final decoded = jsonDecode(responseBody);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final obj = _pickStudentMap(decoded);

        print("✅ LOCKER ASSIGNED SUCCESSFULLY");
        print("🆔 Student: $studentId → Locker: $lockerId");

        return {
          "success": true,
          "message":
          (decoded["message"] ?? "Locker assigned successfully").toString(),
          "data": obj != null ? StudentModel.fromJson(obj) : null,
        };
      }

      if (response.statusCode == 422) {
        if (decoded is Map && decoded["errors"] is Map<String, dynamic>) {
          final allErrors = (decoded["errors"] as Map<String, dynamic>)
              .values
              .expand((e) => e as Iterable)
              .join("\n");
          return {"success": false, "message": allErrors};
        }
      }

      return {
        "success": false,
        "message":
        (decoded["message"] ?? "Failed to assign locker").toString(),
      };
    } catch (e, stack) {
      print("💥 EXCEPTION IN ASSIGN LOCKER");
      print("❌ ERROR: $e");
      print("📛 STACKTRACE:\n$stack");
      return {"success": false, "message": e.toString()};
    }
  }


  /// student search
  Future<List<Map<String, dynamic>>> searchStudents({
    required String query,
  }) async {
    try {
      // ✅ Always convert to String (IMPORTANT)
      final token = _storage.read('auth_token')?.toString() ?? '';
      final vendorId = _storage.read('vendor_id')?.toString() ?? '';

      // ✅ Use Uri with queryParameters (auto encode)
      final uri = Uri.parse(AppConstat.student).replace(
        queryParameters: {
          "vendor_id": vendorId,
          "search": query.toString(),
        },
      );

      final resp = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("🔍 SEARCH URL: $uri");
      print("📥 RAW RESPONSE: ${resp.body}");

      if (resp.statusCode == 200) {
        final decoded = json.decode(resp.body);

        print("🧠 DECODED TYPE: ${decoded.runtimeType}");

        // ✅ Case 1
        if (decoded is List) {
          return decoded
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }

        // ✅ Case 2
        if (decoded is Map && decoded['data'] is List) {
          return (decoded['data'] as List)
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }

        // ✅ Case 3 (Laravel pagination)
        if (decoded is Map &&
            decoded['data'] is Map &&
            decoded['data']['data'] is List) {
          return (decoded['data']['data'] as List)
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }

      return [];
    } catch (e, stack) {
      print("❌❌❌ SEARCH ERROR: $e");
      print("📛 STACK TRACE: $stack");
      return [];
    }
  }
}
