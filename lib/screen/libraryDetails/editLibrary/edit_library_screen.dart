import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:library_managment/screen/libraryDetails/add_hall_screen.dart';
import 'package:library_managment/screen/libraryDetails/editLibrary/edit_hall_screen.dart';
import 'package:library_managment/utils/app_constant.dart';
import 'package:library_managment/utils/colors.dart';
import '../../../data/controller/libraryInfo/library_info_controller.dart';
import '../../../data/model/libraryInfo/library_info_model.dart';
import '../../../helper/image_picker_cropper.dart';

class EditLibraryScreen extends StatefulWidget {
  const EditLibraryScreen({super.key});

  @override
  State<EditLibraryScreen> createState() => _EditLibraryScreenState();
}

class _EditLibraryScreenState extends State<EditLibraryScreen> {
  final _formKey = GlobalKey<FormState>();

  final LibraryInfoController libraryController =
      Get.isRegistered<LibraryInfoController>()
          ? Get.find<LibraryInfoController>()
          : Get.put(LibraryInfoController(), permanent: true);

  // Text controllers
  final TextEditingController libraryNameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController localityController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController pinCodeController = TextEditingController();

  String? _selectedState;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  // Files chosen by user (override any URL preview)
  File? logoFile;
  File? photoFile;
  File? qr1File;
  File? qr2File;

  // URLs from API (for prefilled previews)
  String? logoUrl;
  String? photoUrl;
  String? qr1Url;
  String? qr2Url;

  LibraryInfoModel? current; // selected model

  @override
  void initState() {
    super.initState();

    // If already loaded (e.g., another screen loaded earlier)
    if (libraryController.libraries.isNotEmpty) {
      _prefillFromModel(libraryController.libraries.first);
    }

    // Fire exactly once on the NEXT change
    once(libraryController.libraries, (List<LibraryInfoModel> list) {
      if (list.isNotEmpty) {
        _prefillFromModel(list.first);
      }
    });

    // Make sure fetch runs if empty
    if (libraryController.libraries.isEmpty) {
      libraryController.fetchLibraries().then((_) {
        // Manual kick (in case 'once' didn't see the first mutation)
        if (libraryController.libraries.isNotEmpty && current == null) {
          _prefillFromModel(libraryController.libraries.first);
        }
      });
    }
  }

  String _mapStateFromApi(String? api) {
    final v = (api ?? '').toLowerCase();
    if (v == 'uttar pradesh' || v == 'u.p.' || v == 'up') return 'UP';
    if (v == 'madhya pradesh' || v == 'm.p.' || v == 'mp') return 'MP';
    return api ?? '';
  }

  final List<String> _states = ["UP", "MP", "Delhi", "Maharashtra"];

  void _prefillFromModel(LibraryInfoModel m) {
    current = m;
    libraryNameController.text = m.libraryName ?? '';
    addressController.text = m.address ?? '';
    localityController.text = m.locality ?? '';
    cityController.text = m.city ?? '';
    pinCodeController.text = (m.pincode ?? '').toString();

    final mapped = _mapStateFromApi(m.state);
    _selectedState = _states.contains(mapped) ? mapped : null;

    startTime = _parseTimeOfDay(m.startTime);
    endTime = _parseTimeOfDay(m.endTime);

    logoUrl = m.logo;
    photoUrl = m.photo;
    qr1Url = m.qr1;
    qr2Url = m.qr2;

    if (mounted) setState(() {});
  }

  TimeOfDay? _parseTimeOfDay(String? t) {
    if (t == null || t.isEmpty) return null;
    try {
      // supports "HH:mm:ss" or "HH:mm"
      final parts = t.split(':');
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      return TimeOfDay(hour: h, minute: m);
    } catch (_) {
      return null;
    }
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final hh = tod.hour.toString().padLeft(2, '0');
    final mm = tod.minute.toString().padLeft(2, '0');
    return "$hh:$mm:00";
  }

  // Pick image (Logo/Photo/QR)
  Future<void> _pickImage(String type) async {
    try {
      // Type ke hisaab se aspect ratio change kar sakte ho
      double ratio = 1; // default square

      if (type == "photo") {
        ratio = 1; // ya 4 / 3, ya jo chaho
      } else if (type == "logo") {
        ratio = 1; // square logo
      } else if (type == "qr1" || type == "qr2") {
        ratio = 1; // QR mostly square
      }

      final file = await pickAndCropImage(
        context,
        aspectRatio: ratio,
      );

      if (file == null) return;

      setState(() {
        if (type == "logo") {
          logoFile = file;
          logoUrl = null;
        } else if (type == "photo") {
          photoFile = file;
          photoUrl = null;
        } else if (type == "qr1") {
          qr1File = file;
          qr1Url = null;
        } else if (type == "qr2") {
          qr2File = file;
          qr2Url = null;
        }
      });
    } catch (e) {
      debugPrint("❌ Error picking/cropping image: $e");
    }
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart
          ? (startTime ?? TimeOfDay.now())
          : (endTime ?? TimeOfDay.now()),
    );
    if (picked != null) {
      setState(() {
        if (isStart)
          startTime = picked;
        else
          endTime = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (startTime == null || endTime == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please select start & end time")),
        );
        return;
      }

      final String libName = libraryNameController.text.trim();
      final String st = _formatTimeOfDay(startTime!);
      final String et = _formatTimeOfDay(endTime!);
      final String addr = addressController.text.trim();
      final String cty = cityController.text.trim();
      final String loc = localityController.text.trim();
      final String state = _selectedState ?? "";
      final String pin = pinCodeController.text.trim();

      try {
        if (current?.id != null) {
          await libraryController.updateLibrary(
            id: current!.id!,
            libraryName: libName,
            startTime: st,
            endTime: et,
            address: addr,
            city: cty,
            locality: loc,
            state: state,
            pincode: pin,
            logo: logoFile,
            photo: photoFile,
            qr1: qr1File,
            qr2: qr2File,
          );
        } else {
          await libraryController.createLibrary(
            libraryName: libName,
            startTime: st,
            endTime: et,
            address: addr,
            city: cty,
            locality: loc,
            state: state,
            pincode: pin,
            logo: logoFile,
            photo: photoFile,
            qr1: qr1File,
            qr2: qr2File,
          );
        }

        final msg = libraryController.message.value.toLowerCase();
        if (msg.contains("success")) {
          Get.to(() => const EditHallScreen());
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(libraryController.message.value.isEmpty
                    ? "Something went wrong"
                    : libraryController.message.value)),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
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
      body: SafeArea(
        child: Obx(() {
          final loading = libraryController.isLoading.value;
          return Stack(
            children: [
              SingleChildScrollView(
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
                          color: Colors.orange),
                      const SizedBox(height: 20),

                      const Text("Library Details & Hall Setup",
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87)),
                      const SizedBox(height: 20),

                      _buildTextField("Library Name",
                          controller: libraryNameController),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickTime(true),
                              child: _timeBox(startTime != null
                                  ? "Start: ${startTime!.format(context)}"
                                  : "Select Start Time"),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickTime(false),
                              child: _timeBox(endTime != null
                                  ? "End: ${endTime!.format(context)}"
                                  : "Select End Time"),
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
                          controller: localityController,
                          hint: "Area / Locality"),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField("City",
                                controller: cityController, hint: "City"),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedState,
                              decoration: InputDecoration(
                                labelText: "State",
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                filled: true,
                                fillColor: Colors.grey.shade100,
                              ),
                              items: ["UP", "MP", "Delhi", "Maharashtra"]
                                  .map((s) => DropdownMenuItem(
                                      value: s, child: Text(s)))
                                  .toList(),
                              onChanged: (val) =>
                                  setState(() => _selectedState = val),
                            ),
                          ),
                        ],
                      ),
                      //
                      // _buildTextField("City",
                      //     controller: cityController, hint: "City"),
                      // const SizedBox(height: 16),
                      //
                      // DropdownButtonFormField<String>(
                      //   value: _selectedState,
                      //   decoration: InputDecoration(
                      //     labelText: "State",
                      //     border: OutlineInputBorder(
                      //         borderRadius: BorderRadius.circular(12)),
                      //     filled: true,
                      //     fillColor: Colors.grey.shade100,
                      //   ),
                      //   items: ["UP", "MP", "Delhi", "Maharashtra"]
                      //       .map((s) =>
                      //           DropdownMenuItem(value: s, child: Text(s)))
                      //       .toList(),
                      //   onChanged: (val) =>
                      //       setState(() => _selectedState = val),
                      // ),
                      const SizedBox(height: 16),

                      _buildTextField("PIN Code",
                          controller: pinCodeController, hint: "6-digit PIN"),
                      const SizedBox(height: 16),

                      _uploadButton(
                        "Upload Logo (Optional)",
                        "Tap to upload",
                        "logo",
                        logoFile,
                        initialUrl: (logoUrl != null && logoUrl!.isNotEmpty)
                            ? "${AppConstat.baseUrl}$logoUrl"
                            : null,
                      ),
                      const SizedBox(height: 16),

                      _uploadButton(
                        "Upload Photos (Optional)",
                        "Tap to upload",
                        "photo",
                        photoFile,
                        initialUrl:
                            (photoUrl != null && photoUrl.toString().isNotEmpty)
                                ? "${AppConstat.baseUrl}$photoUrl"
                                : null,
                      ),
                      const SizedBox(height: 16),

                      const Text("Upload QR Codes",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),

                      _uploadButton(
                        "Upload QR 1",
                        "Tap to upload",
                        "qr1",
                        qr1File,
                        initialUrl:
                            (qr1Url != null && qr1Url.toString().isNotEmpty)
                                ? "${AppConstat.baseUrl}$qr1Url"
                                : null,
                      ),
                      const SizedBox(height: 16),

                      _uploadButton(
                        "Upload QR 2",
                        "Tap to upload",
                        "qr2",
                        qr2File,
                        initialUrl:
                            (qr2Url != null && qr2Url.toString().isNotEmpty)
                                ? "${AppConstat.baseUrl}$qr2Url"
                                : null,
                      ),
                      const SizedBox(height: 30),

                      SizedBox(
                        width: double.infinity, // 👈 full width
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: loading ? null : _submit,
                          child: loading
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text(
                                    "Save & Continue",
                                    style: TextStyle(
                                        color: Colors.black, fontSize: 16),
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (loading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.05),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }

  Widget _timeBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
      child: Text(text, style: const TextStyle(color: Colors.black87)),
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

  /// Shows either picked file OR initial network url (if any)
  Widget _uploadButton(
      String label, String hint, String type, File? selectedFile,
      {String? initialUrl}) {
    Widget preview;
    if (selectedFile != null) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child:
            Image.file(selectedFile, width: 60, height: 60, fit: BoxFit.cover),
      );
    } else if (initialUrl != null && initialUrl.isNotEmpty) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child:
            Image.network(initialUrl, width: 60, height: 60, fit: BoxFit.cover),
      );
    } else {
      preview = Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(8)),
        child: const Icon(Icons.image, color: Colors.white70),
      );
    }

    final trailingName = selectedFile != null
        ? selectedFile.path.split('/').last
        : (initialUrl != null && initialUrl.isNotEmpty
            ? initialUrl.split('/').last
            : hint);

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
            preview,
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
                      trailingName ?? hint,
                      style: TextStyle(
                          fontSize: 13,
                          color: (selectedFile != null ||
                                  (initialUrl != null && initialUrl.isNotEmpty))
                              ? Colors.black87
                              : Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ]),
            ),
            const Icon(Icons.upload_file, color: Colors.blue),
          ],
        ),
      ),
    );
  }
}
