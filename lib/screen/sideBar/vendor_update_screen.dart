import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/data/controller/auth/vendor_controller.dart';
import 'package:library_managment/utils/colors.dart';

class VendorUpdateScreen extends StatefulWidget {
  const VendorUpdateScreen({super.key});

  @override
  State<VendorUpdateScreen> createState() => _VendorUpdateScreenState();
}

class _VendorUpdateScreenState extends State<VendorUpdateScreen> {
  final _formKey = GlobalKey<FormState>();
  final VendorController controller = Get.put(VendorController());

  final _fullNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _libraryNameController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  // void _loadVendorData() {
  //   // 👇 Pre-fill existing vendor data from controller
  //   final vendor = controller.vendorData.value;
  //   if (vendor != null) {
  //     _fullNameController.text = vendor.fullName ?? "";
  //     _mobileController.text = vendor.mobileNumber ?? "";
  //     _emailController.text = vendor.email ?? "";
  //     _libraryNameController.text = vendor.libraryName ?? "";
  //     _addressController.text = vendor.address ?? "";
  //   }
  // }

  // Future<void> _updateVendorProfile() async {
  //   if (!_formKey.currentState!.validate()) return;
  //
  //   final updatedData = {
  //     "full_name": _fullNameController.text.trim(),
  //     "mobile_number": _mobileController.text.trim(),
  //     "email": _emailController.text.trim(),
  //     "library_name": _libraryNameController.text.trim(),
  //     "address": _addressController.text.trim(),
  //   };
  //
  //   print("📦 Updating vendor => $updatedData");
  //
  //   await controller.updateVendor(updatedData);
  //
  //   if (controller.error.isEmpty) {
  //     Get.snackbar(
  //       "Success",
  //       "Profile updated successfully",
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.green.shade50,
  //       colorText: Colors.green.shade700,
  //     );
  //   } else {
  //     Get.snackbar(
  //       "Error",
  //       controller.error.value,
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.red.shade50,
  //       colorText: Colors.red.shade700,
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: const Text(
          "Update Profile",
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          return controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTextField(
                    controller: _fullNameController,
                    label: "Full Name",
                    validator: (v) =>
                    v!.isEmpty ? "Enter your name" : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _mobileController,
                    label: "Mobile Number",
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                    v!.isEmpty ? "Enter mobile number" : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _emailController,
                    label: "Email",
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) =>
                    v!.contains("@") ? null : "Invalid email",
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _libraryNameController,
                    label: "Library Name",
                    validator: (v) =>
                    v!.isEmpty ? "Enter library name" : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _addressController,
                    label: "Address",
                    validator: (v) =>
                    v!.isEmpty ? "Enter address" : null,
                  ),
                  const SizedBox(height: 24),

                  // ✅ Update Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding:
                        const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: (){},
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: const Text(
                        "Update Profile",
                        style:
                        TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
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
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[100],
      ),
      validator: validator,
    );
  }
}
