import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'employee_model.dart';
import 'employee_service.dart';

class EmployeeController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<EmployeeModel> employeeList = <EmployeeModel>[].obs;

  @override
  void onInit() {
    fetchEmployees();
    super.onInit();
  }

  /// 🔹 GET Employees
  Future<void> fetchEmployees() async {
    try {
      isLoading.value = true;

      final response = await EmployeeService.getEmployees();

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);

        employeeList.value = List<EmployeeModel>.from(
          decoded['data'].map(
            (e) => EmployeeModel.fromJson(e),
          ),
        );
      } else {
        //Get.snackbar('Error', 'Failed to fetch employees');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 CREATE Employee
  Future<void> createEmployee({
    required String vendorName,
    required String email,
    required String mobile,
    required String password,
    required String address,
  }) async {
    try {
      isLoading.value = true;

      final response = await EmployeeService.createEmployee({
        "vendor_name": vendorName,
        "email": email,
        "mobile_number": mobile,
        "password": password,
        "password_confirmation": password,
        "address": address,
        "status": "active",
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchEmployees();
        Get.back();
        Get.snackbar(
          'Success',
          'Employee created successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else if (response.statusCode == 422) {
        final decoded = jsonDecode(response.body);

        String errorMessage = 'Validation error';

        if (decoded['errors'] != null && decoded['errors'] is Map) {
          final errors = decoded['errors'] as Map<String, dynamic>;
          errorMessage = errors.values.first[0];
        } else if (decoded['message'] != null) {
          errorMessage = decoded['message'];
        }

        Get.snackbar(
          'Error',
          errorMessage,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade500,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Error',
          'Create employee failed (${response.statusCode})',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 UPDATE Employee
  Future<void> updateEmployee({
    required int id,
    required String vendorName,
    required String email,
    required String address,
  }) async {
    try {
      isLoading.value = true;

      final response = await EmployeeService.updateEmployee(
        id,
        {
          "vendor_name": vendorName,
          "email": email,
          "address": address,
        },
      );

      if (response.statusCode == 200) {
        await fetchEmployees();
        Get.back();
        Get.snackbar('Success', 'Employee updated successfully');
      } else {
        Get.snackbar('Error', 'Update failed');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// 🔹 DELETE Employee
  Future<void> deleteEmployee(int id) async {
    try {
      isLoading.value = true;

      final response = await EmployeeService.deleteEmployee(id);

      if (response.statusCode == 200) {
        employeeList.removeWhere((e) => e.id == id);
        Get.snackbar('Deleted', 'Employee deleted');
      } else {
        Get.snackbar('Error', 'Delete failed');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
