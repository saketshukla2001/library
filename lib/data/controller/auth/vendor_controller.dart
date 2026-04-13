import 'package:get/get.dart';
import '../../model/auth/vendor_model.dart';
import '../../service/auth/vendor_service.dart';

class VendorController extends GetxController {
  final VendorService _vendorService = VendorService();

  var isLoading = false.obs;
  var vendor = Rxn<VendorModel>();
  var message = "".obs;
  var error = "".obs;

  /// ================= REGISTER VENDOR =================
  Future<Map<String, dynamic>> registerVendor(
      Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      error.value = "";
      message.value = "";

      final result = await _vendorService.registerVendor(data);

      // ✅ SUCCESS
      if (result["success"] == true) {
        if (result["data"] != null) {
          vendor.value = VendorModel.fromJson(result["data"]);
        }
        message.value =
            result["message"]?.toString() ?? "Vendor registered successfully!";
      }
      // ❌ ERROR
      else {
        error.value = result["message"]?.toString() ?? "Registration failed";
      }

      return result; // 🔥 MOST IMPORTANT LINE
    } catch (e) {
      error.value = e.toString();
      return {
        "success": false,
        "message": e.toString(),
      };
    } finally {
      isLoading.value = false;
    }
  }

  /// ================= LOAD PROFILE =================
  Future<void> loadVendorProfileByToken() async {
    try {
      isLoading.value = true;
      error.value = "";
      message.value = "";

      final v = await _vendorService.getVendorProfileByToken();

      if (v != null) {
        vendor.value = v;
        message.value = "Profile fetched successfully!";
      } else {
        error.value = "Failed to fetch vendor profile";
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// ================= UPDATE VENDOR =================
  Future<Map<String, dynamic>> updateVendor({
    String? fullName,
    String? mobileNumber,
    String? email,
    String? status,
  }) async {
    try {
      isLoading.value = true;
      error.value = "";
      message.value = "";

      final res = await _vendorService.updateVendor(
        fullName: fullName,
        mobileNumber: mobileNumber,
        email: email,
        status: status,
      );

      if (res["success"] == true) {
        message.value = res["message"]?.toString() ?? "Updated successfully!";
        if (res["data"] != null) {
          vendor.value = VendorModel.fromJson(res["data"]);
        } else {
          await loadVendorProfileByToken();
        }
      } else {
        error.value = res["message"]?.toString() ?? "Update failed";
      }

      return res; // 🔥 RETURN RESPONSE
    } catch (e) {
      error.value = e.toString();
      return {
        "success": false,
        "message": e.toString(),
      };
    } finally {
      isLoading.value = false;
    }
  }
}
