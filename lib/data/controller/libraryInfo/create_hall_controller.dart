import 'package:get/get.dart';
import '../../model/libraryInfo/create_hall_model.dart';
import '../../service/library/create_hall_service.dart';

class CreateHallController extends GetxController {
  /// Loader
  var isLoading = false.obs;

  /// Currently selected hall (reactive)
  var hall = Rxn<CreateHallModel>(); // ✅ this allows null safely

  /// All halls fetched from API
  var halls = <CreateHallModel>[].obs;

  /// Messages
  var message = "".obs;
  var errorMessage = "".obs;

  /// Service instance
  final CreateHallService _service = CreateHallService();

  /// ✅ Fetch all halls (API call)
  Future<void> fetchHalls() async {
    try {
      isLoading(true);
      errorMessage.value = "";
      message.value = "";

      print("📡 Fetching halls...");
      final result = await _service.fetchHalls();

      print("✅ Halls fetched: ${result.length}");
      halls.assignAll(result);

      // Auto-select first hall if none selected
      if (result.isNotEmpty && hall.value == null) {
        hall.value = result.first;
      }

      message.value = "Halls fetched successfully.";
    } catch (e) {
      print("❌ Error in fetchHalls: $e");
      errorMessage.value = "Failed to fetch halls: $e";
      halls.clear();
    } finally {
      isLoading(false);
    }
  }

  /// ✅ Create a new hall and refresh list
  Future<bool> createHall({
    required String hallName,
    required int totalSeats,
    required int totalLocker,
    required String lockerPrefix,
    required String type,
    required List<String> facilities,
  }) async {
    try {
      isLoading.value = true;
      message.value = "";

      final response = await _service.createHall(
        hallName: hallName,
        totalSeats: totalSeats,
        type: type,
        facilities: facilities,
        totalLocker: totalLocker,
        lockerPrefix: lockerPrefix,
      );

      if (response["success"] == true) {
        final newHall = response["data"] as CreateHallModel;

        /// ✅ Add new hall into list and select it
        halls.add(newHall);
        hall.value = newHall;

        message.value = response["message"];
        print("✅ New Hall Created: ${newHall.hallName}");

        return true; // 🔥 IMPORTANT
      } else {
        message.value = response["message"];
        print("⚠️ Hall creation failed: ${response["message"]}");
        return false; // 🔥 IMPORTANT
      }
    } catch (e) {
      message.value = "Error: $e";
      print("❌ Exception in createHall: $e");
      return false; // 🔥 IMPORTANT
    } finally {
      isLoading.value = false;
    }
  }


  /// update hall

  Future<void> updateHall({
    required int id,
    required String hallName,
    required int totalSeats,
    required int totalLocker,
    required String lockerPrefix,
    required String type,
    required List<String> facilities,
    bool refreshList = false,
  }) async {
    try {
      isLoading(true);
      message.value = "";

      print("🔁 Updating hall id=$id ...");
      final response = await _service.updateHall(
        id: id,
        hallName: hallName,
        totalSeats: totalSeats,
        type: type,
        facilities: facilities,
        totalLocker: totalLocker,
        lockerPrefix: lockerPrefix,
      );

      if (response["success"] == true) {
        final updated = response["data"] as CreateHallModel;
        message.value = response["message"] ?? "Hall updated.";

        final idx = halls.indexWhere((h) => h.id == updated.id);
        if (idx != -1) {
          halls[idx] = updated;
          halls.refresh();
          print("✅ Hall updated in local list at index $idx: ${updated.hallName}");
        } else {
          halls.add(updated);
          print("⚠️ Updated hall not found in list — added as new: ${updated.hallName}");
        }

        hall.value = updated;

        if (refreshList) {
          await fetchHalls();
        }
      } else {
        final msg = response["message"] ?? "Update failed";
        message.value = msg;
        print("⚠️ updateHall failed: $msg");
      }
    } catch (e, st) {
      message.value = "Error: $e";
      print("❌ Exception in updateHall: $e\n$st");
    } finally {
      isLoading(false);
    }
  }



}
