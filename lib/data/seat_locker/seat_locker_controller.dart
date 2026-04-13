import 'package:get/get.dart';
import 'package:library_managment/data/seat_locker/seat_locker_service.dart';
import 'package:library_managment/data/seat_locker/seat_model.dart';
import 'package:library_managment/data/seat_locker/LockerModel.dart';

class SeatLockerController extends GetxController {
  final SeatLockerService service = SeatLockerService();

  /// 🔄 Loading states (separate = safe UI)
  var isSeatsLoading = false.obs;
  var isLockersLoading = false.obs;

  /// 📦 Data
  var seats = <SeatModel>[].obs;
  var lockers = <LockerModel>[].obs;

  /// 🏛 Selected Hall
  final selectedHallId = RxnInt();

  @override
  void onInit() {
    super.onInit();
    // initial load only if hallId set later
  }

  /// 🔹 Call when hall is selected / changed
  Future<void> setHall(int hallId) async {
    if (selectedHallId.value == hallId) return;

    selectedHallId.value = hallId;
    await Future.wait([
      loadSeats(hallId: hallId),
      loadLockers(hallId: hallId),
    ]);
  }

  /// 🔹 Load Seats by hall_id
  Future<void> loadSeats({int? hallId}) async {
    try {
      isSeatsLoading(true);
      seats.value = await service.fetchSeats(hallId: hallId);
    } catch (e) {
      Get.snackbar("Seats Error", e.toString());
    } finally {
      isSeatsLoading(false);
    }
  }

  /// 🔹 Load Lockers by hall_id
  Future<void> loadLockers({int? hallId}) async {
    try {
      isLockersLoading(true);
      lockers.value = await service.fetchLockers(hallId: hallId);
    } catch (e) {
      Get.snackbar("Lockers Error", e.toString());
    } finally {
      isLockersLoading(false);
    }
  }

  /// 🔁 Manual Refresh
  Future<void> refreshAll() async {
    final hallId = selectedHallId.value;
    if (hallId == null) return;

    await Future.wait([
      loadSeats(hallId: hallId),
      loadLockers(hallId: hallId),
    ]);
  }
}
