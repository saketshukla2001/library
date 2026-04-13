import 'package:get/get.dart';
import 'package:library_managment/data/admin/admin_controller.dart';

import 'data/controller/auth/vendor_controller.dart';
import 'data/controller/libraryInfo/library_info_controller.dart';
import 'data/controller/notification/notification_controller.dart';
import 'data/employee/employee_controller.dart';
import 'data/seat_locker/seat_locker_controller.dart';
import 'data/states/controller.dart';


class AppBinding {
  static void init() {

    Get.put<LocationController>(LocationController(), permanent: true,);
    Get.put<VendorController>(VendorController(), permanent: true,);
    Get.put<SeatLockerController>(SeatLockerController(), permanent: true,);
    Get.put<LibraryInfoController>(LibraryInfoController(), permanent: true,);
    Get.put<EmployeeController>(EmployeeController(), permanent: true,);
    Get.put<NotificationController>(NotificationController(), permanent: true,);
    Get.put<AdminController>(AdminController(),);

  }
}
