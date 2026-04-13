import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // <- needed for TextInputFormatter
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:library_managment/screen/student/seat_selection_screen.dart';
import 'package:library_managment/utils/colors.dart';
import 'package:image_cropper/image_cropper.dart';
import 'dart:typed_data';
import 'package:crop_your_image/crop_your_image.dart';

import '../../helper/image_picker_cropper.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController middleNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController altPhoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController parentPhoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  String? gender;
  String? idProof;

  File? studentPhoto;
  File? idImage;

  final ImagePicker picker = ImagePicker();

  final CropController _cropController = CropController();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900, 1),
      lastDate: DateTime(2100, 12),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.redAccent,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      dobController.text =
          "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
    }
  }

  bool _isValidDOB(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    try {
      final parts = value.split('/');
      if (parts.length != 3) return false;
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]);
      final dt = DateTime(year, month, day);
      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);
      if (dt.isAfter(todayOnly)) return false; // DOB cannot be in future
      return true;
    } catch (_) {
      return false;
    }
  }

  void _submitForm() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please correct the errors in the form"),
            backgroundColor: Colors.redAccent),
      );
      return;
    }

    if (studentPhoto == null) {
      // errors should be visible through FormFields, but show a fallback snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please upload required images"),
            backgroundColor: Colors.redAccent),
      );
      return;
    }

    String fullName = [
      firstNameController.text.trim(),
      middleNameController.text.trim(),
      lastNameController.text.trim()
    ].where((name) => name.isNotEmpty).join(" ");

    final studentData = {
      "name": fullName,
      "firstName": firstNameController.text.trim(),
      "middleName": middleNameController.text.trim(),
      "lastName": lastNameController.text.trim(),
      "dob": dobController.text.trim(),
      "gender": gender,
      "phone": phoneController.text.trim(),
      "altPhone": altPhoneController.text.trim(),
      "email": emailController.text.trim(),
      "parentPhone": parentPhoneController.text.trim(),
      "idProof": idProof,
      "address": addressController.text.trim(),
      "studentPhoto": studentPhoto?.path,
      "idImage": idImage?.path,
    };

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Student Data Saved ✅")),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SeatSelectionScreen(studentData: studentData),
      ),
    );
  }

  @override
  void dispose() {
    firstNameController.dispose();
    middleNameController.dispose();
    lastNameController.dispose();
    dobController.dispose();
    phoneController.dispose();
    altPhoneController.dispose();
    emailController.dispose();
    parentPhoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(
                  "First Name *",
                  "Enter first name",
                  controller: firstNameController,
                  required: true,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "First name is required";
                    }
                    if (value.trim().length < 2) {
                      return "Name must be at least 2 characters";
                    }
                    if (value.trim().length > 50) {
                      return "Name must be less than or equal to 50 characters";
                    }
                    return null;
                  },
                ),
                _buildTextField(
                  "Middle Name",
                  "Enter middle name",
                  controller: middleNameController,
                  required: false,
                ),
                _buildTextField(
                  "Last Name *",
                  "Enter last name",
                  controller: lastNameController,
                  required: true,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "First name is required";
                    }
                    if (value.trim().length < 2) {
                      return "Name must be at least 2 characters";
                    }
                    if (value.trim().length > 50) {
                      return "Name must be less than or equal to 50 characters";
                    }
                    return null;
                  },
                ),

                // DOB as TextFormField (readOnly) so it gets validated
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: dobController,
                    readOnly: true,
                    onTap: () => _selectDate(context),
                    decoration: InputDecoration(
                      labelText: "Date of Birth *",
                      hintText: "DD/MM/YYYY",
                      prefixIcon: const Icon(Icons.calendar_today),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Date of Birth is required";
                      }
                      if (!_isValidDOB(value.trim())) {
                        return "Enter a valid DOB (not in future)";
                      }
                      return null;
                    },
                  ),
                ),

                _buildDropdown(
                  "Gender *",
                  ["Male", "Female", "Other"],
                  (val) => setState(() => gender = val),
                  value: gender,
                ),

                const SizedBox(height: 10),

                // Student Photo FormField
                FormField<File?>(
                  initialValue: studentPhoto,
                  builder: (state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final file =
                                await pickAndCropImage(context, aspectRatio: 1);
                            if (file != null) {
                              setState(() {
                                studentPhoto = file;
                              });
                              state.didChange(file);
                            }
                          },
                          icon: const Icon(Icons.upload),
                          label: const Text("Upload Student Photo *"),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (studentPhoto != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(studentPhoto!,
                                height: 120, fit: BoxFit.cover),
                          ),
                        if (state.hasError)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(state.errorText ?? "",
                                style: const TextStyle(
                                    color: Colors.redAccent, fontSize: 12)),
                          ),
                      ],
                    );
                  },
                  validator: (file) {
                    if (file == null) return "Student photo is required";
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                // Primary Phone (required)
                _buildTextField(
                  "Primary Phone *",
                  "10-digit mobile",
                  controller: phoneController,
                  required: true,
                  keyboardType: TextInputType.phone,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty)
                      return "Mobile number is required";
                    final v = value.trim();
                    if (v.length != 10) return "Enter valid 10-digit number";
                    return null;
                  },
                ),

                // Email (required)
                _buildTextField(
                  "Email Address *",
                  "name@example.com",
                  controller: emailController,
                  required: true,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty)
                      return "Email is required";
                    if (!emailRegex.hasMatch(value.trim()))
                      return "Enter valid email address";
                    return null;
                  },
                ),

                // Parent Phone (optional, validate if filled)
                _buildTextField(
                  "Parent/Guardian Phone",
                  "10-digit mobile (optional)",
                  controller: parentPhoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    if (value.trim().length != 10)
                      return "Enter valid 10-digit number";
                    return null;
                  },
                ),

                _buildDropdown(
                  "Identity Proof",
                  ["Aadhaar", "PAN", "Voter ID"],
                  (val) => setState(() => idProof = val),
                  value: idProof,
                  required: false,
                ),

                // ID Proof Image FormField
                FormField<File?>(
                  initialValue: idImage,
                  builder: (state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final file =
                                await pickAndCropImage(context, aspectRatio: 1);
                            if (file != null) {
                              setState(() {
                                idImage = file;
                              });
                              state.didChange(file);
                            }
                          },
                          icon: const Icon(Icons.upload),
                          label: const Text("Upload ID Proof Image"),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (idImage != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(idImage!,
                                height: 120, fit: BoxFit.cover),
                          ),
                        if (state.hasError)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(state.errorText ?? "",
                                style: const TextStyle(
                                    color: Colors.redAccent, fontSize: 12)),
                          ),
                      ],
                    );
                  },
                ),

                const SizedBox(
                  height: 20,
                ),

                _buildTextField(
                  "Residential Address *",
                  "Line 1, Line 2, Area, Locality, Pincode, City, State",
                  controller: addressController,
                  maxLines: 2,
                  required: true,
                  keyboardType: TextInputType.streetAddress,
                ),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    // Trigger form field validations including FormField file validators
                    // by first saving and validating
                    final valid = _formKey.currentState?.validate() ?? false;
                    if (valid) {
                      _formKey.currentState?.save();
                      _submitForm();
                    } else {
                      // focus to first error - optional
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text("Please fix errors before proceeding"),
                            backgroundColor: Colors.redAccent),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text(
                    "Next",
                    style: TextStyle(color: Colors.black, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Common TextField with validation + formatters
  Widget _buildTextField(
    String label,
    String hint, {
    required TextEditingController controller,
    bool required = false,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        validator: validator ??
            (value) {
              if (required && (value == null || value.trim().isEmpty)) {
                return "$label is required";
              }
              return null;
            },
      ),
    );
  }

  /// Dropdown (with current value + required)
  Widget _buildDropdown(
    String label,
    List<String> items,
    ValueChanged<String?> onChanged, {
    String? value,
    bool required = true, // 👈 new
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        validator: (val) {
          if (required && (val == null || val.isEmpty)) {
            return "$label is required";
          }
          return null;
        },
        onChanged: onChanged,
        dropdownColor: Colors.white,
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
      ),
    );
  }
}
