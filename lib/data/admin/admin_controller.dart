import 'package:get/get.dart';
import 'admin_service.dart';
import 'admin_model.dart';

class AdminController extends GetxController {
  final AdminService _adminService = AdminService();

  final Rxn<AdminData> adminData = Rxn<AdminData>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> fetchAdminProfile() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final profile = await _adminService.getAdminProfile();
      if (profile != null && profile.success && profile.data != null) {
        adminData.value = profile.data;
      } else {
        adminData.value = null;
        errorMessage.value = 'Failed to load admin profile';
      }
    } catch (e) {
      adminData.value = null;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
