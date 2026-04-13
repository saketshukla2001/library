import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:library_managment/screen/libraryDetails/add_hall_screen.dart';
import 'package:library_managment/utils/colors.dart';
import '../../data/controller/libraryInfo/library_info_controller.dart';
import '../../data/states/controller.dart';
import '../../helper/image_picker_cropper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LibraryInfoScreen extends StatefulWidget {
  final String libraryName;

  const LibraryInfoScreen({
    super.key,
    required this.libraryName
  });

  @override
  State<LibraryInfoScreen> createState() => _LibraryInfoScreenState();
}

class _LibraryInfoScreenState extends State<LibraryInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final LibraryInfoController libraryController =
      Get.find<LibraryInfoController>();
  final LocationController locationController = Get.find<LocationController>();

  // Controllers for text fields
  final TextEditingController libraryNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController localityController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();

  String selectedStateName = "";
  String selectedCityName = "";

  int? _selectedStateId;
  int? _selectedCityId;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  File? logoFile;
  File? photoFile;
  File? qr1File;
  File? qr2File;

  @override
  void initState() {
    super.initState();
    libraryNameController.text = widget.libraryName;
  }


  // Pick image (Logo/Photo)
  Future<void> _pickImage(String type) async {
    try {
      final file = await pickAndCropImage(
        context,
        aspectRatio: 1, // square, change if needed
      );

      if (file == null) return;

      setState(() {
        if (type == "logo") {
          logoFile = file;
        } else if (type == "photo") {
          photoFile = file;
        } else if (type == "qr1") {
          qr1File = file;
        } else if (type == "qr2") {
          qr2File = file;
        }
      });
    } catch (e) {
      debugPrint("❌ Error picking/cropping image: $e");
    }
  }

  // Pick time
  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          startTime = picked;
        } else {
          endTime = picked;
        }
      });
    }
  }

  // Submit form
  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (startTime == null || endTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select start & end time")),
        );
        return;
      }

      String selectedStateName = "";
      String selectedCityName = "";

      if (_selectedStateId != null) {
        final state = locationController.states
            .firstWhereOrNull((e) => e.id == _selectedStateId);
        selectedStateName = state?.name ?? "";
      }

      if (_selectedCityId != null) {
        final city = locationController.cities
            .firstWhereOrNull((e) => e.id == _selectedCityId);
        selectedCityName = city?.name ?? "";
      }

      await libraryController.createLibrary(
        libraryName: libraryNameController.text,
        startTime:
            "${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}:00",
        endTime:
            "${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}:00",
        address: addressController.text,
        city: selectedCityName,
        locality: localityController.text,
        state: selectedStateName ?? "",
        pincode: pinCodeController.text,
        logo: logoFile,
        photo: photoFile,
        qr1: qr1File,
        qr2: qr2File,
      );

      if (libraryController.message.value.contains("success")) {
        Get.to(() => const HallSetupScreen());
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(libraryController.message.value)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF5),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text("Library Information",
            style: TextStyle(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step Indicator
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Step 2 of 4",
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold)),
                    Text("50% completed",
                        style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: 0.5,
                  backgroundColor: Colors.grey.shade300,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 20),

                const Text("Library Details & Hall Setup",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
                const SizedBox(height: 20),

                // Library Name
                _buildTextField("Library Name",
                    controller: libraryNameController),
                const SizedBox(height: 16),

                // Start & End Time
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _pickTime(true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade400),
                          ),
                          child: Text(
                            startTime != null
                                ? "Start: ${startTime!.format(context)}"
                                : "Select Start Time",
                            style: const TextStyle(color: Colors.black87),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () => _pickTime(false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade400),
                          ),
                          child: Text(
                            endTime != null
                                ? "End: ${endTime!.format(context)}"
                                : "Select End Time",
                            style: const TextStyle(color: Colors.black87),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _buildTextField("Address",
                    controller: addressController,
                    hint: "Building, street, landmark"),
                const SizedBox(height: 16),

                _buildTextField("Locality",
                    controller: localityController, hint: "Area / Locality"),
                const SizedBox(height: 16),

                // State dropdown
                Obx(() {
                  return DropdownButtonFormField<int>(
                    value: _selectedStateId,
                    decoration: InputDecoration(
                      labelText: "State",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                    dropdownColor: Colors.white,
                    items: locationController.states.map((state) {
                      return DropdownMenuItem<int>(
                        value: state.id,
                        child: Text(state.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedStateId = val;
                          _selectedCityId = null;
                        });
                        locationController
                            .onStateSelected(val); // 🔥 fetch cities
                      }
                    },
                    validator: (val) =>
                        val == null ? "Please select state" : null,
                  );
                }),
                const SizedBox(height: 16),

                Obx(() {
                  return DropdownButtonFormField<int>(
                    value: _selectedCityId,
                    decoration: InputDecoration(
                      labelText: "City",
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                    dropdownColor: Colors.white,
                    items: locationController.cities.map((city) {
                      return DropdownMenuItem<int>(
                        value: city.id,
                        child: Text(city.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => _selectedCityId = val);
                    },
                    validator: (val) =>
                        val == null ? "Please select city" : null,
                  );
                }),
                const SizedBox(height: 16),

                buildPinCodeField(
                  label: "PIN Code",
                  controller: pinCodeController,
                  hint: "Enter 7-9 digit PIN",
                ),
                const SizedBox(height: 16),

                _uploadButton("Upload Logo (Optional)", "Tap to upload", "logo",
                    logoFile),
                const SizedBox(height: 16),

// Upload Photo
                _uploadButton("Upload Photos (Optional)", "Tap to upload",
                    "photo", photoFile),
                const SizedBox(height: 16),

// Upload QR1
                Text("Upload QR Codes",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                _uploadButton("Upload QR 1", "Tap to upload", "qr1", qr1File),
                const SizedBox(height: 16),

// Upload QR2
                _uploadButton("Upload QR 2", "Tap to upload", "qr2", qr2File),
                const SizedBox(height: 30),

                Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: libraryController.isLoading.value
                            ? null
                            : () {
                                _submit();
                              },
                        child: libraryController.isLoading.value
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: const Text("Save & Continue",
                                    style: TextStyle(
                                        color: Colors.black, fontSize: 16)),
                              ),
                      ),
                )),
                const SizedBox(height: 50),
              ],

            )),
      ),
    );
  }

  Widget buildPinCodeField({
    required String label,
    required TextEditingController controller,
    String hint = "",
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number, // 🔢 Number keyboard
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly, // Only digits
            LengthLimitingTextInputFormatter(9),     // Max 9 digits
          ],
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "PIN Code is required";
            }
            if (value.length < 7) {
              return "PIN Code must be at least 7 digits";
            }
            if (value.length > 9) {
              return "PIN Code must be at most 9 digits";
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildTextField(String label,
      {String? hint, TextEditingController? controller}) {
    return TextFormField(
      controller: controller,
      validator: (val) => val == null || val.isEmpty ? "Required" : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade100,
      ),
    );
  }

  Widget _uploadButton(
      String label, String hint, String type, File? selectedFile) {
    return GestureDetector(
      onTap: () => _pickImage(type),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ✅ Image preview
            if (selectedFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  selectedFile,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.image, color: Colors.white70),
              ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(
                    selectedFile != null
                        ? selectedFile.path.split('/').last
                        : hint,
                    style: TextStyle(
                      fontSize: 13,
                      color:
                          selectedFile != null ? Colors.black87 : Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const Icon(Icons.upload_file, color: Colors.blue),
          ],
        ),
      ),
    );
  }
}
