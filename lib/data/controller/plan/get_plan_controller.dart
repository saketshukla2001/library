import 'package:get/get.dart';
import 'package:library_managment/data/service/plan/get_plan_service.dart';
import '../../model/plan/plan_response.dart';

class GetPlanController extends GetxController {
  final GetPlanService _planService = GetPlanService();

  var isLoading = false.obs;
  var subscriptionPlans = <SubscriptionPlan>[].obs;
  var error = ''.obs;

  /// 🔹 Fetch plans from API (flattened)
  Future<void> fetchPlans() async {
    try {
      isLoading.value = true;
      error.value = '';

      final plans = await _planService.fetchPlans();

      if (plans.isNotEmpty) {
        subscriptionPlans.assignAll(plans);
        print('✅ Controller loaded plans: ${plans.length}');
      } else {
        print('⚠️ No plans found.');
        subscriptionPlans.clear();
      }
    } catch (e, st) {
      error.value = e.toString();
      print('❌ Error in controller: $e\n$st');
      subscriptionPlans.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
