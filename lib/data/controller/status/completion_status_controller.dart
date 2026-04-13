import 'package:get/get.dart';
import 'package:library_managment/screen/bottomNavBar/bottom_nav_bar.dart';
import '../../../screen/libraryDetails/add_hall_screen.dart';
import '../../../screen/libraryDetails/library_info_screen.dart';
import '../../../screen/libraryDetails/profile_completion_screen.dart';
import '../../../screen/libraryDetails/student_subscription_screen.dart';
import '../../model/status/completion_status_model.dart';
import '../../service/status/completion_status_service.dart';

class CompletionStatusController extends GetxController {
  final CompletionStatusService service;
  final String? libraryName;

  var status = CompletionStatusModel(
    libraryFilled: false,
    hallFilled: false,
    planFilled: false,
  ).obs;

  var isLoading = false.obs;

  CompletionStatusController({required this.service, this.libraryName,});

  Future<void> loadCompletionStatus() async {
    try {
      isLoading.value = true;
      final result = await service.fetchCompletionStatus();
      if (result != null) {
        status.value = result;


        if (!result.libraryFilled) {
          Get.offAll(() => LibraryInfoScreen(libraryName: libraryName.toString()));
        } else if (!result.hallFilled) {

          Get.offAll(() => HallSetupScreen());
        } else if (!result.planFilled) {
          Get.offAll(() => StudentSubscriptionScreen());
        } else {
          // Get.offAll(() => ProfileCompletionScreen());
          Get.offAll(() => BottomNavBar());
        }
      }
    } finally {
      isLoading.value = false;
    }
  }
}
