import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/screen/bottomNavBar/bottom_nav_bar.dart';
import 'package:library_managment/utils/colors.dart';
import '../../data/controller/auth/vendor_controller.dart';
import '../../data/model/auth/vendor_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  // ✅ Ensure single instance (assigned in initState)
  late VendorController controller;

  // Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _libraryNameController = TextEditingController();
  final _addressController = TextEditingController();

  Worker? _vendorWorker;
  bool _prefilled = false;

  @override
  void initState() {
    super.initState();

    // ✅ Use existing controller if already registered, else create once
    controller = Get.isRegistered<VendorController>()
        ? Get.find<VendorController>()
        : Get.put(VendorController(), permanent: true);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // 1) Load vendor
      await controller.loadVendorProfileByToken();

      // 2) If value already available, populate immediately
      final v = controller.vendor.value;
      if (v != null) {
        _populateFields(v);
      }

      // 3) Also watch for future changes
      _vendorWorker = ever<VendorModel?>(controller.vendor, (val) {
        if (val != null) _populateFields(val);
      });
    });
  }

  void _populateFields(VendorModel v) {
    final full = (v.vendorName ?? "").trim();
    final parts = full.split(RegExp(r"\s+"));
    final first = parts.isNotEmpty ? parts.first : "";
    final last = parts.length > 1 ? parts.sublist(1).join(" ") : "";

    _firstNameController.text = first;
    _lastNameController.text = last;

    _mobileController.text = v.mobileNumber ?? "";
    _emailController.text = v.email ?? "";
    _libraryNameController.text = v.libraryName ?? "";
    _addressController.text = v.address ?? "";

    if (!_prefilled) {
      setState(() {
        _prefilled = true;
      });
    }

    // Debug
    // print("✅ Prefilled -> fn=$first, ln=$last, mob=${_mobileController.text}, email=${_emailController.text}");
  }

  @override
  void dispose() {
    _vendorWorker?.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _libraryNameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submitLibraryInfo() async {
    if (!_formKey.currentState!.validate()) return;

    final fullName =
    "${_firstNameController.text.trim()} ${_lastNameController.text.trim()}".trim();
    final mobile = _mobileController.text.trim();
    final email = _emailController.text.trim();

    /// ✅ Debug prints
    print("===== 📝 EDIT PROFILE FORM DATA =====");
    print("Full Name: $fullName");
    print("Mobile   : $mobile");
    print("Email    : $email");
    print("Email    : $email");
    print("=====================================");

    await controller.updateVendor(
      fullName: fullName,
      mobileNumber: mobile,
      email: email,
      status: null,
    );

    /// ✅ Debug response
    print("===== API RESPONSE =====");
    print("Success Message: ${controller.message.value}");
    print("Error Message  : ${controller.error.value}");
    print("========================");

    if (controller.error.isEmpty) {
      Get.snackbar(
        "Success",
        controller.message.isNotEmpty
            ? controller.message.value
            : "Profile updated!",
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.to(BottomNavBar(initialIndex: 3));
    } else {
      Get.snackbar(
        "Error",
        controller.error.value,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: const Text(
          "Update Profile",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          final loading = controller.isLoading.value && !_prefilled;

          return loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(
                    controller: _firstNameController,
                    label: "First Name",
                    validator: (v) => v!.trim().isEmpty ? "Enter first name" : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _lastNameController,
                    label: "Last Name",
                    validator: (v) => v!.trim().isEmpty ? "Enter last name" : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _mobileController,
                    label: "Mobile Number",
                    keyboardType: TextInputType.phone,
                    readOnly: true, // 👈 add this
                    validator: (v) => v!.trim().isEmpty ? "Enter mobile" : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _emailController,
                    label: "Email",
                    keyboardType: TextInputType.emailAddress,
                    readOnly: true, // 👈 add this
                    validator: (v) => v!.contains("@") ? null : "Invalid email",
                  ),
                  // const SizedBox(height: 16),
                  // _buildTextField(
                  //   controller: _libraryNameController,
                  //   label: "Library Name",
                  //   validator: (v) => v!.trim().isEmpty ? "Enter library name" : null,
                  // ),
                  // const SizedBox(height: 16),
                  // _buildTextField(
                  //   controller: _addressController,
                  //   label: "Address",
                  //   validator: (v) => v!.trim().isEmpty ? "Enter address" : null,
                  // ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _submitLibraryInfo,
                          icon: const Icon(Icons.save, color: Colors.black),
                          label: const Text(
                            "Update",
                            style: TextStyle(fontSize: 16, color: Colors.black),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool readOnly = false, // 👈 new parameter
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      readOnly: readOnly, // 👈 apply here
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: readOnly ? Colors.grey[200] : Colors.grey[100], // 👈 subtle UI cue
      ),
    );
  }
}
