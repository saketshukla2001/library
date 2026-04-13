import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:library_managment/data/model/auth/login_model.dart';
import 'package:library_managment/data/service/auth/login_service.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  var vendor = Rxn<LoginModel>();
  var token = "".obs;
  var message = "".obs;
  var vendorId = 0.obs;

  // 👇 NEW
  var libraryName = "".obs;

  final LoginService _authService = LoginService();
  final box = GetStorage();

  Future<void> login(String login, String password) async {
    try {
      isLoading.value = true;
      message.value = "";

      final response = await _authService.login(login, password);

      if (response["success"]) {
        vendor.value = response["vendor"];
        token.value = response["token"];
        message.value = response["message"];

        final id = response["vendor"].id;
        vendorId.value = id;

        // 👇 GET LIBRARY NAME FROM MODEL
        libraryName.value = response["vendor"].libraryName ?? "";

        // Save in storage
        box.write("vendor_id", id);
        box.write("auth_token", response["token"]);
        box.write("library_name", libraryName.value);

        print("✅ Token saved: ${response["token"]}");
        print("✅ Vendor ID saved: $id");
        print("✅ Library Name saved: ${libraryName.value}");
      } else {
        message.value = response["message"];
      }
    } catch (e) {
      print("Error: $e");
      message.value = "Something went wrong: Login Fail";
    } finally {
      isLoading.value = false;
    }
  }

  String? getToken() {
    return box.read("auth_token");
  }

  String? getLibraryName() {
    return box.read("library_name");
  }

  void clearToken() {
    box.remove("auth_token");
    box.remove("library_name");
    vendor.value = null;
    token.value = "";
    libraryName.value = "";
    print("🚮 Token & Library cleared");
  }
}
