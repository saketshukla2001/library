import 'package:get/get.dart';
import '../../model/locker/locker_model.dart';
import '../../service/locker/locker_create_service.dart';


class GetCreateLockerController extends GetxController {
  final LockerCreateService _service = LockerCreateService();

  var lockers = <Locker>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  /// Fetch all lockers
  Future<void> fetchLockers() async {
    try {
      isLoading(true);
      errorMessage('');
      final result = await _service.fetchLockers();
      lockers.assignAll(result);
    } catch (e) {
      errorMessage('Failed to fetch lockers: $e');
    } finally {
      isLoading(false);
    }
  }

  /// Create locker
  Future<void> createLocker({
    required int hallId,
    required String code,
    String status = 'vacant',
    List<String>? meta,
  }) async {
    try {
      isLoading(true);
      final success = await _service.createLocker(
        hallId: hallId,
        code: code,
        status: status,
        meta: meta,
      );
      if (success) {
        await fetchLockers();
        Get.snackbar('Success', 'Locker created successfully');
      } else {
        Get.snackbar('Error', 'Failed to create locker');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }



  /// Delete locker
  Future<void> deleteLocker(int id) async {
    try {
      isLoading(true);
      final success = await _service.deleteLocker(id);
      if (success) {
        lockers.removeWhere((locker) => locker.id == id);
        Get.snackbar('Deleted', 'Locker deleted successfully');
      } else {
        Get.snackbar('Error', 'Failed to delete locker');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading(false);
    }
  }
}
