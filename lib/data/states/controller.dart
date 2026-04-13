import 'package:get/get.dart';
import 'package:library_managment/data/states/service.dart';

import 'model.dart';

class LocationController extends GetxController {
  final LocationService _service = LocationService();

  // Loading
  var isLoadingStates = false.obs;
  var isLoadingCities = false.obs;

  // Data
  var states = <StateModel>[].obs;
  var cities = <CityModel>[].obs;

  // Selected
  var selectedStateId = RxnInt();
  var selectedCityId = RxnInt();

  @override
  void onInit() {
    super.onInit();
    fetchStates();
  }

  /// ================= FETCH STATES =================
  Future<void> fetchStates() async {
    try {
      isLoadingStates.value = true;
      states.value = await _service.getStates();
    } catch (e) {
      Get.snackbar("Error", "Failed to load states");
    } finally {
      isLoadingStates.value = false;
    }
  }

  /// ================= FETCH CITIES =================
  Future<void> fetchCities(int stateId) async {
    try {
      isLoadingCities.value = true;
      cities.clear();
      selectedCityId.value = null;

      cities.value = await _service.getCitiesByState(stateId);
    } catch (e) {
      Get.snackbar("Error", "Failed to load cities");
    } finally {
      isLoadingCities.value = false;
    }
  }

  /// ================= STATE CHANGE =================
  void onStateSelected(int id) {
    selectedStateId.value = id;
    fetchCities(id);
  }

  /// ================= CITY CHANGE =================
  void onCitySelected(int id) {
    selectedCityId.value = id;
  }
}
