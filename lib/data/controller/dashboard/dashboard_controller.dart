
import 'package:get/get.dart';
import '../../model/dashboard/dashboard_model.dart';
import '../../service/dashboard/dashboard_service.dart';

class DashboardController extends GetxController {
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var dashboard = Rxn<DashboardData>();

  final DashboardService service = DashboardService();

  Future<void> fetchDashboard() async {
    isLoading.value = true;
    errorMessage.value = "";

    try {
      dashboard.value = await service.fetchDashboard();
    } catch (e) {
      errorMessage.value = e.toString();
    }

    isLoading.value = false;
  }
}
