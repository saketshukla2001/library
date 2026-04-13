import 'dart:io';
import 'package:get/get.dart';
import '../../model/libraryInfo/library_info_model.dart';
import '../../service/library/library_info_service.dart';

class LibraryInfoController extends GetxController {
  var isLoading = false.obs;
  var library = Rxn<LibraryInfoModel>();
  final selected = Rxn<LibraryInfoModel>();
  var libraries = <LibraryInfoModel>[].obs;
  var message = "".obs;
  var errorMessage = "".obs;

  final LibraryInfoService _service = LibraryInfoService();
  void select(LibraryInfoModel lib) => selected.value = lib;

  Future<void> createLibrary({
    required String libraryName,
    required String startTime,
    required String endTime,
    required String address,
    required String city,
    required String locality,
    required String state,
    required String pincode,
    File? logo,
    File? photo,
    File? qr1,
    File? qr2,
  }) async {
    try {
      isLoading.value = true;
      message.value = "";

      final response = await _service.createLibrary(
        libraryName: libraryName,
        startTime: startTime,
        endTime: endTime,
        address: address,
        city: city,
        locality: locality,
        state: state,
        pincode: pincode,
        logo: logo,
        photo: photo,
        qr1: qr1,
        qr2: qr2,
      );

      if (response["success"]) {
        library.value = response["data"];
        message.value = response["message"];
      } else {
        message.value = response["message"];
      }
    } catch (e) {
      message.value = "Error: $e";
    } finally {
      isLoading.value = false;
    }
  }



  Future<void> fetchLibraries() async {
    try {
      isLoading.value = true;
      errorMessage.value = "";
      final result = await _service.fetchLibraries();
      libraries.assignAll(result);

      if (selected.value == null && libraries.isNotEmpty) {
        selected.value = libraries.first;
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateLibrary({
    required int id,
    required String libraryName,
    required String startTime,
    required String endTime,
    required String address,
    required String city,
    required String locality,
    required String state,
    required String pincode,
    File? logo,
    File? photo,
    File? qr1,
    File? qr2,
  }) async {
    try {
      isLoading.value = true;
      message.value = "";

      final response = await _service.updateLibrary(
        id: id,
        libraryName: libraryName,
        startTime: startTime,
        endTime: endTime,
        address: address,
        city: city,
        locality: locality,
        state: state,
        pincode: pincode,
        logo: logo,
        photo: photo,
        qr1: qr1,
        qr2: qr2,
      );

      if (response["success"] == true) {
        final updated = response["data"] as LibraryInfoModel;
        library.value = updated;
        message.value = response["message"];

        /// ✅ List ke andar item update karo so UI reflect ho
        final index = libraries.indexWhere((e) => e.id == updated.id);
        if (index != -1) {
          libraries[index] = updated;
          libraries.refresh();
        }
      } else {
        message.value = response["message"];
      }
    } catch (e) {
      message.value = "Error: $e";
    } finally {
      isLoading.value = false;
    }
  }

}
