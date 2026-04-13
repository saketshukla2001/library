import 'package:get/get.dart';
import '../../model/locker/locker_assignment_model.dart';
import '../../service/locker/locker_service.dart';



class LockerController extends GetxController {
  final LockerService _service = LockerService();

  var isLoading = false.obs;
  var assignments = <LockerAssignmentModel>[].obs;
  var message = "".obs;
  var errorMessage = "".obs;

  /// Fetch assignments (first page by default)
  Future<void> fetchAssignments({
    int page = 1,
    String? search,
  }) async {
    try {
      isLoading(true);
      errorMessage.value = "";
      message.value = "";

      print("📡 LockerController.fetchAssignments(page=$page, search=$search)");

      final list = await _service.fetchAssignments(
        page: page,
        search: search,
      );

      assignments.assignAll(list);
      message.value = "Assignments fetched: ${list.length}";
    } catch (e) {
      errorMessage.value = "Failed to fetch assignments: $e";
      assignments.clear();
      print("❌ fetchAssignments error: $e");
    } finally {
      isLoading(false);
    }
  }

  /// Assign locker
  Future<bool> assignLocker({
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
    try {
      isLoading(true);
      final resp = await _service.assignLocker(
        studentId: studentId,
        hallId: hallId,
        lockerId: lockerId,
        planName: planName,
        startDate: startDate,
        endDate: endDate,
        fee: fee,
        paymentStatus: paymentStatus,
        notes: notes,
          vendorId : vendorId,
      );

      print("🔹 assignLocker response: $resp");

      final success = resp['success'] == true;
      message.value = resp['message']?.toString() ?? (success ? "Assigned" : "Failed");
      if (success) {
        await fetchAssignments();
        return true;
      } else {
        final existing = resp['existing_assignment'];
        if (existing != null) {
          errorMessage.value = resp['message'] ?? "Already assigned";
          print("⚠️ existing_assignment: $existing");
        }
        return false;
      }
    } catch (e) {
      errorMessage.value = "Assign failed: $e";
      print("❌ assignLocker error: $e");
      return false;
    } finally {
      isLoading(false);
    }
  }

  /// Renew assignment
  Future<bool> renewAssignment({required int assignmentId, required String endDateIso}) async {
    try {
      isLoading(true);
      final updated = await _service.renewAssignment(assignmentId: assignmentId, endDateIso: endDateIso);
      final idx = assignments.indexWhere((a) => a.id == updated.id);
      if (idx != -1) {
        assignments[idx] = updated;
        assignments.refresh();
      }
      message.value = "Renewed successfully";
      return true;
    } catch (e) {
      errorMessage.value = "Renew failed: $e";
      print("❌ renewAssignment error: $e");
      return false;
    } finally {
      isLoading(false);
    }
  }
}
