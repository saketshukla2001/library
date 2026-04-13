import 'package:get/get.dart';
import '../../model/subscription/subscription_model.dart';
import '../../service/subscription/subscription_service.dart';


class SubscriptionController extends GetxController {
  final SubscriptionService _service = SubscriptionService();

  final items = <SubscriptionType>[].obs;
  final isLoading = false.obs;
  final error = RxnString();

  final selected = Rxn<SubscriptionType>();

  @override
  void onInit() {
    super.onInit();
    fetchAll();
  }

  /// Fetch all subscription types and replace current list
  Future<void> fetchAll() async {
    isLoading.value = true;
    error.value = null;

    try {
      final List<SubscriptionType> list = await _service.getAll();
      items.value = list;
    } catch (e) {
      error.value = e.toString();
      items.clear();
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh (same as fetchAll)
  Future<void> refresh() async {
    await fetchAll();
  }

  /// Fetch single by id (returns the item or null on error)
  Future<SubscriptionType?> fetchById(int id) async {
    isLoading.value = true;
    error.value = null;

    try {
      final SubscriptionType item = await _service.getById(id);
      selected.value = item;
      return item;
    } catch (e) {
      error.value = e.toString();
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Select item locally (no network)
  void select(SubscriptionType item) => selected.value = item;

  /// Clear error
  void clearError() => error.value = null;
}
