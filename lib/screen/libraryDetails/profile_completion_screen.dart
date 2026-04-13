import 'dart:developer' as dev;
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:library_managment/screen/bottomNavBar/bottom_nav_bar.dart';
import 'package:library_managment/utils/colors.dart';
import '../../data/controller/libraryInfo/library_info_controller.dart';
import '../../data/model/libraryInfo/library_info_model.dart';

class ProfileCompletionScreen extends StatefulWidget {
  const ProfileCompletionScreen({super.key});

  @override
  State<ProfileCompletionScreen> createState() => _ProfileCompletionScreenState();
}

class _ProfileCompletionScreenState extends State<ProfileCompletionScreen> {
  // Single, permanent instance
  final LibraryInfoController libraryInfoController =
  Get.put(LibraryInfoController(), permanent: true);

  XFile? _selectedDoc;
  final ImagePicker picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    libraryInfoController.fetchLibraries();
  }

  void showProfileCompletedDialog(BuildContext context, String labCode) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Profile Completed",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        labCode, // <-- CODE SHOWN HERE
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 12),

                const Text(
                  "Congratulations! Your profile has been created successfully. You can now add students to your library.",
                  style: TextStyle(color: Colors.black87, fontSize: 14),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Get.offAll(() => BottomNavBar());
                    },
                    child: const Text("Go to Dashboard", style: TextStyle(color: Colors.black, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: const Text("Profile Completion", style: TextStyle(color: Colors.black)),
      ),
      body: SafeArea(
        child: Obx(() {
          final loading = libraryInfoController.isLoading.value;
          final List<LibraryInfoModel> libs = libraryInfoController.libraries;
          final LibraryInfoModel? lib = libs.isNotEmpty ? libs.first : null; // <-- pick first
        
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step Indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Step 4 of 4", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    Text("100% completed", style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
                const SizedBox(height: 8),
                const LinearProgressIndicator(value: 1, backgroundColor: Colors.redAccent, color: Colors.redAccent),
                const SizedBox(height: 20),
        
                // Summary Section
                const Text("Summary", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _summaryRow("Owner", "Completed"),
                const SizedBox(height: 8),
                _summaryRow("Library Info", "Completed"),
                const SizedBox(height: 8),
                _summaryRow("Plans", "Completed"),
                const SizedBox(height: 8),
        
                // Show current Library Code (read-only)
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.redAccent),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Text("Library Code:", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          loading
                              ? "Loading..."
                              : (lib == null ? "Not found" : lib.code), // <-- CODE HERE
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
        
                const SizedBox(height: 20),
        
                // Documents
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Documents", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final picked = await picker.pickImage(source: ImageSource.gallery);
                        if (picked != null) {
                          setState(() => _selectedDoc = picked);
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        height: 200,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.primaryColor,
                        ),
                        alignment: Alignment.center,
                        child: _selectedDoc == null
                            ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.upload_file, size: 35, color: Colors.grey),
                            SizedBox(height: 6),
                            Text("Upload Document Image", style: TextStyle(color: Colors.grey)),
                          ],
                        )
                            : ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(_selectedDoc!.path),
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (_selectedDoc != null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedDoc!.name.isNotEmpty ? _selectedDoc!.name : _selectedDoc!.path.split('/').last,
                            style: const TextStyle(color: Colors.black54),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _selectedDoc = null),
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                          ),
                        ],
                      ),
                  ],
                ),
        
                const SizedBox(height: 20),
        
                // Completion
                const Text("Completion", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Text("Profile status", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    Spacer(),
                    Text("100%", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
                LinearProgressIndicator(
                  value: 1,
                  color: Colors.green,
                  backgroundColor: Colors.grey.shade300,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(12),
                ),
        
                const SizedBox(height: 30),
        
                // Back + Finish
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Back"),
                      ),
                    ),
                    const SizedBox(width: 12),
        
                    // Finish
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: loading
                            ? null
                            : () {
                          dev.log('[LIB] loading=$loading, libs=${libs.length}');
                          if (lib == null) {
                            Get.snackbar(
                              "Error",
                              "Library not found 😕",
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.redAccent,
                              colorText: Colors.white,
                            );
                            return;
                          }
                          final code = lib.code.trim();
                          if (code.isEmpty) {
                            Get.snackbar(
                              "Error",
                              "Library code not found 😕",
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.redAccent,
                              colorText: Colors.white,
                            );
                            return;
                          }
                          showProfileCompletedDialog(context, code);
                        },
                        child: Text(
                          loading ? "Loading..." : "Finish",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _summaryRow(String title, String status) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.redAccent),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: status == "Completed" ? Colors.redAccent : Colors.grey.shade400,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(status, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
