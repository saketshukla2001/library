// lib/screen/auth/sign_up_screen.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/data/admin/admin_controller.dart';
import 'package:library_managment/screen/auth/login_screen.dart';
import 'package:library_managment/utils/colors.dart';
import '../../appValidation/validation.dart';
import '../../data/controller/auth/vendor_controller.dart';
import '../../data/service/otp/otp_service.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_snackbar.dart';
import 'package:flutter/services.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final VendorController controller = Get.put(VendorController());
  final AdminController adminController = Get.put(AdminController());

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _libraryNameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // OTP UI controllers + states
  final _otpController = TextEditingController();
  String? _generatedOtp;
  String? _lastProviderResponse; // debug text from provider
  bool otpSent = false;
  bool isSendingOtp = false;
  bool isVerifyingOtp = false;
  bool mobileVerified = false;

  // timers
  int resendSecondsLeft = 0;
  Timer? _resendTimer;
  Timer? _expiryTimer;

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _libraryNameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _otpController.dispose();
    _resendTimer?.cancel();
    _expiryTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer([int seconds = 30]) {
    _resendTimer?.cancel();
    setState(() => resendSecondsLeft = seconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() {
        resendSecondsLeft--;
        if (resendSecondsLeft <= 0) {
          t.cancel();
        }
      });
    });
  }

  void _startExpiryTimer([int seconds = 300]) {
    _expiryTimer?.cancel();
    _expiryTimer = Timer(Duration(seconds: seconds), () {
      setState(() {
        _generatedOtp = null;
        otpSent = false;
      });
      Get.snackbar("OTP expired", "Please request a new OTP.");
    });
  }

  // Send OTP via CustomSmsService which generates 4-digit OTP and returns it in response (dev only)
  Future<void> _sendOtp() async {
    String mobileInput = _mobileController.text.trim();

    // ❌ Empty check
    if (mobileInput.isEmpty) {
      Get.snackbar("Error", "Please enter mobile number");
      return;
    }

    // ❌ Only digits allowed
    if (!RegExp(r'^[0-9]+$').hasMatch(mobileInput)) {
      Get.snackbar("Error", "Mobile number must contain only digits");
      return;
    }

    // ❌ Must be exactly 10 digits
    if (mobileInput.length != 10) {
      showAppSnackbar(
        title: "Invalid Number",
        message: "Mobile number must be 10 digits",
      );
      return;
    }

    String mobileRaw = "91$mobileInput";

    final admin = Get.find<AdminController>().adminData.value;

    if (admin == null || admin.authKey == null || admin.templateId == null) {
      Get.snackbar(
        "Error",
        "Unable to load SMS settings. Please contact admin.",
      );
      return;
    }

    setState(() {
      isSendingOtp = true;
      otpSent = false;
      mobileVerified = false;
      _generatedOtp = null;
      _lastProviderResponse = null;
      _otpController.clear();
    });

    try {
      final resp = await OtpService.sendOtp(
        mobile: mobileRaw,
        authKey: admin.authKey!,
        templateId: admin.templateId!,
      );

      if (resp['success'] == true) {
        setState(() {
          otpSent = true;
          _generatedOtp = resp['otpIfPresent']?.toString();
          _lastProviderResponse = resp['rawBody']?.toString();
        });

        _startResendTimer(30);
        _startExpiryTimer(300);

        if (_generatedOtp != null) {
          print("🔐 DEV OTP: $_generatedOtp");
        }

        Get.snackbar("OTP Sent", "OTP sent to $mobileRaw");
      } else {
        final err = resp['body'] ?? resp['error'] ?? "Failed to send OTP";
        Get.snackbar("Failed", err.toString());
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to send OTP: $e");
    } finally {
      setState(() => isSendingOtp = false);
    }
  }

  // Verify OTP locally
  Future<void> _verifyOtp() async {
    String mobileRaw = _mobileController.text.trim();
    final otp = _otpController.text.trim();

    if (mobileRaw.isEmpty || otp.isEmpty) {
      Get.snackbar("Error", "Enter mobile and OTP");
      return;
    }

    // 🔥 Auto add 91
    if (!mobileRaw.startsWith("91")) {
      mobileRaw = "91$mobileRaw";
    }

    // 🔥 Fetch dynamic admin SMS settings
    final admin = Get.find<AdminController>().adminData.value;

    if (admin == null || admin.authKey == null) {
      Get.snackbar(
          "Error", "Unable to load SMS settings. Please contact admin.");
      return;
    }

    setState(() {
      isVerifyingOtp = true;
    });

    try {
      // 🔥 CALL MSG91 V5 VERIFY API (dynamic authKey)
      final resp = await OtpService.verifyOtp(
        mobile: mobileRaw,
        otp: otp,
        authKey: admin.authKey!,
      );

      if (resp['success'] == true) {
        setState(() {
          mobileVerified = true;
        });

        _resendTimer?.cancel();
        _expiryTimer?.cancel();

        Get.snackbar("Verified", "Mobile number verified");
      } else {
        setState(() {
          mobileVerified = false;
        });

        final msg = resp['body'] is Map
            ? (resp['body']['message'] ?? resp['body'].toString())
            : (resp['rawBody'] ?? "Invalid OTP or expired");

        Get.snackbar("Invalid OTP", msg.toString());
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to verify OTP: $e");
    } finally {
      setState(() => isVerifyingOtp = false);
    }
  }

  String parseValidationErrors(Map<String, dynamic> errors) {
    List<String> messages = [];

    errors.forEach((key, value) {
      if (value is List && value.isNotEmpty) {
        messages.add(value.first.toString());
      }
    });

    return messages.join("\n");
  }

  Future<void> _submitLibraryInfo() async {
    if (!_formKey.currentState!.validate()) return;

    if (!mobileVerified) {
      showAppSnackbar(
        title: "Verify Mobile",
        message: "Please verify your mobile number before continuing",
      );
      return;
    }

    if (!mobileVerified) {
      showAppSnackbar(
        title: "Verify Mobile",
        message: "Please verify your mobile number before continuing",
      );
      return;
    }

    if (!Validation.isEmailValid(_emailController.text)) return;

    final data = {
      "full_name": "${_firstNameController.text} ${_lastNameController.text}",
      "library_name": _libraryNameController.text,
      "mobile_number": _mobileController.text,
      "email": _emailController.text,
      "password": _passwordController.text,
      "password_confirmation": _confirmPasswordController.text,
      "address": "Delhi",
    };

    print("📦 Final payload sending to API: $data");

    final result = await controller.registerVendor(data);

    // ✅ SUCCESS
    if (result['success'] == true) {
      showLabIdDialog(context, "LAB1234");
    }
    // ❌ ERROR
    else {
      String message;

      // 🔥 FIELD ERRORS FIRST
      if (result['errors'] != null && result['errors'] is Map) {
        message = parseValidationErrors(
          Map<String, dynamic>.from(result['errors']),
        );
      } else {
        message = result['message'] ?? "Something went wrong";
      }

      showAppSnackbar(
        title: "Error",
        message: message,
      );
    }
  }

  void showLabIdDialog(BuildContext context, String labId) {
    showDialog(
      context: context,
      barrierDismissible: false, // force user to continue
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text(
                "Congratulations!",
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
              const SizedBox(height: 12),
              const Text(
                "Please note it for future reference. Our admin team has been notified.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Get.to(() => LoginScreen());
                    },
                    child: const Text("Continue",
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ])
            ]),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    Widget? suffix,
    bool obscure = false,
    List<TextInputFormatter>? inputFormatters, // 👈 NEW
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      inputFormatters: inputFormatters, // 👈 APPLY HERE
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[100],
        suffixIcon: suffix,
      ),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: const Text("Sign Up",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(children: [
              _buildTextField(
                  controller: _firstNameController,
                  label: "First Name",
                  validator: (v) => v!.isEmpty ? "Enter first name" : null),
              const SizedBox(height: 16),
              _buildTextField(
                  controller: _lastNameController,
                  label: "Last Name",
                  validator: (v) => v!.isEmpty ? "Enter last name" : null),
              const SizedBox(height: 16),

              // Mobile + Send OTP row (mobile input + send button)
              Row(
                children: [
                  Expanded(
                    flex: 7,
                    child: _buildTextField(
                      controller: _mobileController,
                      label: "Mobile Number",
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter
                            .digitsOnly, // 👈 only numbers
                        LengthLimitingTextInputFormatter(
                            10), // 👈 max 10 digits
                      ],
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return "Enter mobile number";
                        }
                        if (v.length != 10) {
                          return "Enter valid 10-digit mobile number";
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: ElevatedButton(
                      onPressed: (isSendingOtp || resendSecondsLeft > 0)
                          ? null
                          : _sendOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isSendingOtp
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              resendSecondsLeft > 0
                                  ? "Resend (${resendSecondsLeft}s)"
                                  : "Send OTP",
                            ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Inline OTP area — shown when otpSent is true or mobileVerified true
              if (otpSent || mobileVerified)
                Card(
                  elevation: 0,
                  color: Colors.grey[50],
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.lock_outline,
                                  size: 18, color: Colors.black54),
                              const SizedBox(width: 8),
                              const Text("Enter OTP",
                                  style:
                                      TextStyle(fontWeight: FontWeight.w600)),
                              const Spacer(),
                              if (mobileVerified)
                                Row(children: const [
                                  Icon(Icons.check_circle, color: Colors.green),
                                  SizedBox(width: 6),
                                  Text("Verified",
                                      style: TextStyle(color: Colors.green))
                                ]),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (_lastProviderResponse != null)
                            Text("Provider response: $_lastProviderResponse",
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey)),
                          const SizedBox(height: 6),
                          if (_generatedOtp != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6.0),
                              child: Row(
                                children: [
                                  const Icon(Icons.bug_report,
                                      size: 14, color: Colors.orange),
                                  const SizedBox(width: 6),
                                  Text("DEV OTP: $_generatedOtp",
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.orange,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          TextFormField(
                            controller: _otpController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              hintText: "Enter 4-digit OTP",
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              filled: true,
                              fillColor: Colors.white,
                              suffixIcon: isVerifyingOtp
                                  ? const Padding(
                                      padding: EdgeInsets.all(12.0),
                                      child: SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2)))
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: (isVerifyingOtp || mobileVerified)
                                    ? null
                                    : _verifyOtp,
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10))),
                                child: isVerifyingOtp
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2))
                                    : const Text("Verify"),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton(
                                onPressed:
                                    (isSendingOtp || resendSecondsLeft > 0)
                                        ? null
                                        : _sendOtp,
                                style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10))),
                                child: const Text("Resend"),
                              ),
                            ),
                          ]),
                        ]),
                  ),
                ),

              const SizedBox(height: 16),
              _buildTextField(
                  controller: _emailController,
                  label: "Email",
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => v!.contains("@") ? null : "Invalid email"),
              const SizedBox(height: 16),
              _buildTextField(
                  controller: _libraryNameController,
                  label: "Library Name",
                  validator: (v) => v!.isEmpty ? "Enter library name" : null),
              const SizedBox(height: 16),

              // Password
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: "Password",
                  suffixIcon: IconButton(
                      icon: Icon(_obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword)),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
                validator: (v) =>
                    v!.length < 6 ? "Password must be 6+ chars" : null,
              ),
              const SizedBox(height: 16),

              // Confirm Password
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirm,
                decoration: InputDecoration(
                  labelText: "Confirm Password",
                  suffixIcon: IconButton(
                      icon: Icon(_obscureConfirm
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _obscureConfirm = !_obscureConfirm)),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
                validator: (v) => v != _passwordController.text
                    ? "Passwords do not match"
                    : null,
              ),
              const SizedBox(height: 24),

              // Buttons
              Row(children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _submitLibraryInfo,
                    icon: const Icon(Icons.arrow_forward, color: Colors.black),
                    label: const Text("Save & Proceed",
                        style: TextStyle(fontSize: 16, color: Colors.black)),
                  ),
                ),
                const SizedBox(width: 12),
                // Expanded(
                //   child: OutlinedButton(
                //     style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                //     onPressed: () {
                //       Get.toNamed(AppRoutes.subscription);
                //     },
                //     child: const Text("Fill Later", style: TextStyle(fontSize: 16)),
                //   ),
                // ),
              ]),

              if (controller.message.isNotEmpty)
                Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(controller.message.value,
                        style: const TextStyle(color: Colors.green))),
            ]),
          ),
        ),
      ),
    );
  }
}
