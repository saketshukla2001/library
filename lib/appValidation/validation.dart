import 'package:flutter/material.dart';

import '../utils/app_snackbar.dart';

class Validation {
  /// ================= EMPTY FIELD =================
  static bool isFieldEmpty({
    required String value,
    required String fieldName,
  }) {
    if (value.trim().isEmpty) {
      showAppSnackbar(
        title: "Required",
        message: "Please enter $fieldName",
      );
      return true;
    }
    return false;
  }

  /// ================= EMAIL VALIDATION =================
  static bool isEmailValid(String email) {
    final regex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (email.trim().isEmpty) {
      showAppSnackbar(
        title: "Invalid Email",
        message: "Please enter your email address",
      );
      return false;
    }

    if (!regex.hasMatch(email.trim())) {
      showAppSnackbar(
        title: "Invalid Email",
        message: "Please enter a valid email address (e.g. abc@gmail.com)",
      );
      return false;
    }
    return true;
  }

  /// ================= MOBILE VALIDATION =================
  static bool isMobileValid(String mobile) {
    final cleaned = mobile.trim();
    final regex = RegExp(r'^[0-9]{10}$'); // 🔥 India-style

    if (cleaned.isEmpty) {
      showAppSnackbar(
        title: "Invalid Mobile",
        message: "Please enter mobile number",
      );
      return false;
    }

    if (!regex.hasMatch(cleaned)) {
      showAppSnackbar(
        title: "Invalid Mobile",
        message: "Please enter a valid 10 digit mobile number",
      );
      return false;
    }

    return true;
  }

  /// ================= PASSWORD LENGTH =================
  static bool isPasswordLength(String password, {int minLength = 6}) {
    if (password.trim().isEmpty) {
      showAppSnackbar(
        title: "Invalid Password",
        message: "Please enter password",
      );
      return false;
    }

    if (password.trim().length < minLength) {
      showAppSnackbar(
        title: "Weak Password",
        message: "Password must be at least $minLength characters",
      );
      return false;
    }
    return true;
  }

  /// ================= PASSWORD MATCH =================
  static bool isPasswordMatch(String password, String confirmPassword) {
    if (password != confirmPassword) {
      showAppSnackbar(
        title: "Password Mismatch",
        message: "Password and confirm password do not match",
      );
      return false;
    }
    return true;
  }

  /// ================= OTP LENGTH =================
  static bool isOtpLength(String otp, {int minLength = 4}) {
    if (otp.trim().length < minLength) {
      showAppSnackbar(
        title: "Invalid OTP",
        message: "OTP must be at least $minLength digits",
      );
      return false;
    }
    return true;
  }

  /// ================= FILE SELECTION =================
  static bool isFileSelected({
    required dynamic file,
    required String message,
  }) {
    if (file == null) {
      showAppSnackbar(
        title: "Required",
        message: message,
      );
      return false;
    }
    return true;
  }
}
