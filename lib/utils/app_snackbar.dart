import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showAppSnackbar({
  required String title,
  required String message,
  IconData icon = Icons.error_outline,
  Color iconColor = Colors.red,
}) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.TOP,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    backgroundColor: Colors.black.withOpacity(0.6), // 🔥 transparent look
    colorText: Colors.white,
    borderRadius: 14,
    icon: Icon(icon, color: iconColor),
    duration: const Duration(seconds: 2),
    isDismissible: true,
    forwardAnimationCurve: Curves.easeOutBack,
    reverseAnimationCurve: Curves.easeIn,
    boxShadows: [
      BoxShadow(
        color: Colors.black.withOpacity(0.25),
        blurRadius: 10,
        offset: const Offset(0, 4),
      )
    ],
  );
}
