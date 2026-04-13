import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../../utils/app_constant.dart';
import '../../model/student/student_model.dart';
import '../../service/student/student_service.dart';

class StudentController extends GetxController {
  final StudentService _studentService = StudentService();
  final box = GetStorage();

  var isLoading = false.obs;
  var message = "".obs;
  var error = "".obs;
  var student = Rxn<StudentModel>();
  var selectedStudent = Rxn<StudentModel>();
  var errorMessage = "".obs;
  var students = <StudentModel>[].obs;
  int currentPage = 1;
  bool hasMore = true;

  var isMoreLoading = false.obs;

  Future<void> createStudent({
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
      isLoading.value = true;
      message.value = "";
      error.value = "";

      final response = await _studentService.createStudent(
        name: name,
        email: email,
        phone: phone,
        address: address,
        gender: gender,
        enrollmentDate: enrollmentDate,
        expiryDate: expiryDate,
        totalAmount: totalAmount,
        paidAmount: paidAmount,
        paymentStatus: paymentStatus,
        hallId: hallId,
        idName: idName,
        subscriptionName: subscriptionName,
        profileImage: profileImage,
        idImage: idImage,
        vendorId: vendorId,
        seatId: seatId,
        lockerId: lockerId.toString(),
      );

      if (response["success"]) {
        student.value = response["data"];
        message.value = response["message"];
        Get.snackbar(
          "Success 🎉",
          message.value,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF4CAF50),
          colorText: const Color(0xFFFFFFFF),
        );
      } else {
        error.value = response["message"];
        Get.snackbar(
          "Error ❌",
          error.value,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFFE53935),
          colorText: const Color(0xFFFFFFFF),
        );
      }
    } catch (e) {
      error.value = e.toString();
      Get.snackbar(
        "Exception 💥",
        error.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: const Color(0xFFFFFFFF),
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getAllStudents({bool loadMore = false}) async {
    final storage = GetStorage();

    try {
      if (loadMore) {
        if (!hasMore) return;
        isMoreLoading.value = true;
        currentPage++;
      } else {
        isLoading.value = true;
        currentPage = 1;
        students.clear();
        hasMore = true;
      }

      final token = storage.read('auth_token') ?? '';
      final vendorId = storage.read('vendor_id') ?? '';

      if (token.isEmpty) {
        errorMessage.value = "No auth token found!";
        return;
      }

      final uri = Uri.parse(
        "${AppConstat.student}?vendor_id=$vendorId&page=$currentPage",
      );

      final response = await http.get(
        uri,
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print("📡 URL => ${response.request?.url}");

      if (response.statusCode != 200) {
        errorMessage.value = "HTTP ${response.statusCode}";
        return;
      }

      final decoded = json.decode(response.body);

      List<dynamic> list = [];

      if (decoded is List) {
        list = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final d = decoded['data'];
        if (d is Map && d['data'] is List) {
          list = d['data'];
        } else if (d is List) {
          list = d;
        }
      }

      final parsed = list.map<StudentModel>((e) {
        return StudentModel.fromJson(Map<String, dynamic>.from(e));
      }).toList();

      if (loadMore) {
        students.addAll(parsed);
      } else {
        students.assignAll(parsed);
      }

      if (parsed.isEmpty) {
        hasMore = false;
      }
    } catch (e) {
      errorMessage.value = e.toString();
      students.clear();
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }

  Future<void> getStudentById(int id) async {
    try {
      isLoading.value = true;
      errorMessage.value = "";
      final result = await _studentService.fetchStudentById(id);
      selectedStudent.value = result;
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStudent({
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
      isLoading.value = true;
      error.value = "";

      final response = await _studentService.updateStudent(
        id: id,
        name: name,
        email: email,
        phone: phone,
        address: address,
        gender: gender,
        enrollmentDate: enrollmentDate,
        expiryDate: expiryDate,
        totalAmount: totalAmount,
        paidAmount: paidAmount,
        paymentStatus: paymentStatus,
        hallId: hallId,
        seat: seat,
        idName: idName,
        subscriptionName: subscriptionName,
        profileImage: profileImage,
        idImage: idImage,
        lockerId: lockerId,
      );

      if (response["success"]) {
        message.value = response["message"];
      } else {
        error.value = response["message"];
      }
    } finally {
      isLoading.value = false;
    }
  }

  //
  Future<void> updateStudentExpiryOnly({
    required int id,
    required String expiryDate,
  }) async {
    try {
      isLoading.value = true;
      error.value = "";
      message.value = "";

      final response = await _studentService.updateStudentExpiry(
        id: id,
        expiryDate: expiryDate,
      );

      if (response["success"] == true) {
        message.value = response["message"] ?? "Expiry updated successfully";
        Get.snackbar("Success ✅", message.value);

        await getAllStudents();
      } else {
        error.value = response["message"] ?? "Update failed";
        Get.snackbar("Error ❌", error.value);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> assignLocker({
    required int studentId,
    required int lockerId,
    required String vendorId,
  }) async {
    isLoading(true);

    final res = await _studentService.assignLockerToStudent(
      studentId: studentId,
      lockerId: lockerId,
      vendorId: vendorId,
    );

    isLoading(false);

    if (res["success"] == true) {
      await getAllStudents(); // refresh list
      return true;
    } else {
      errorMessage.value = res["message"];
      return false;
    }
  }

  /// student searcj
  Future<void> searchStudents(String query) async {
    try {
      isLoading.value = true;

      final data = await _studentService.searchStudents(query: query);

      // 👉 agar tum List<Map> use kar rahe ho
      students.assignAll(
        data.map((e) => StudentModel.fromJson(e)).toList(),
      );

    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

}
