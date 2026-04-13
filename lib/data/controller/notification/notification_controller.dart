import 'package:get/get.dart';
import '../../model/notification/notification_model.dart';
import '../../service/notification/notification_service.dart';

class NotificationController extends GetxController {
  final NotificationService _service = NotificationService();

  var isLoading = false.obs;
  var notifications = <NotificationModel>[].obs;

  // pagination (future ready)
  var page = 1.obs;
  var lastPage = 1.obs;
  final int perPage = 20;

  var errorMessage = ''.obs;
  var isRefreshing = false.obs;
  var isLoadingMore = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInitial();
  }

  Future<void> fetchInitial() async {
    page.value = 1;
    notifications.clear();
    await fetchNotifications();
  }

  /// MAIN FETCH
  Future<void> fetchNotifications({int? pageToFetch}) async {
    final p = pageToFetch ?? page.value;

    try {
      if (p == 1) {
        isLoading.value = true;
      } else {
        isLoadingMore.value = true;
      }

      errorMessage.value = '';

      final resp = await _service.fetchNotifications(
        page: p,
        perPage: perPage,
      );

      if (resp['success'] == true) {
        /// 🔥 IMPORTANT FIX
        final List list =
        resp['data'] is List ? resp['data'] : <dynamic>[];

        final parsed = list
            .map((e) =>
            NotificationModel.fromJson(e as Map<String, dynamic>))
            .toList();

        if (p == 1) {
          notifications.assignAll(parsed);
        } else {
          notifications.addAll(parsed);
        }

        /// API me pagination nahi hai → safe default
        lastPage.value = 1;
        page.value = p;
      } else {
        errorMessage.value =
            resp['message']?.toString() ?? 'Failed to load notifications';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print('🚨 fetchNotifications error: $e');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
      isRefreshing.value = false;
    }
  }

  /// PULL TO REFRESH
  Future<void> refresh() async {
    isRefreshing.value = true;
    page.value = 1;
    await fetchNotifications(pageToFetch: 1);
  }

  /// LOAD MORE (future pagination ready)
  Future<void> loadMore() async {
    if (page.value >= lastPage.value) return;
    final next = page.value + 1;
    page.value = next;
    await fetchNotifications(pageToFetch: next);
  }

  /// DELETE
  Future<void> deleteNotification(NotificationModel model) async {
    if (model.id == null) return;

    final res = await _service.deleteNotification(model.id!);
    if (res['success'] == true) {
      notifications.removeWhere((n) => n.id == model.id);
    } else {
      Get.snackbar('Error', 'Failed to delete notification');
    }
  }
}
