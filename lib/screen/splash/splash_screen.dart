import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../data/controller/status/completion_status_controller.dart';
import '../../data/service/status/completion_status_service.dart';
import '../../routes/app_routes.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final box = GetStorage();

  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  Future<void> _navigateAfterDelay() async {
    /// Wait for splash duration
    await Future.delayed(const Duration(seconds: 3));

    final token = box.read("auth_token");
    final vendorId = box.read("vendor_id");
    print("Token: $token");
    print("Vendor Id = $vendorId");

    if (!mounted) return;

    if (token != null && token.toString().isNotEmpty) {
      // ✅ Token mila → CompletionStatus check karo
      final controller = Get.put(
        CompletionStatusController(service: CompletionStatusService()),
      );

      try {
        await controller.loadCompletionStatus();

      } catch (e) {
        print("⚠️ Exception: $e");

        if (e.toString().contains("401") ||
            e.toString().contains("Unauthenticated")) {
          print("🔒 Token expired or invalid → Redirecting to login...");
          box.remove("auth_token");
          box.remove("vendor_id");
          Get.offAllNamed(AppRoutes.login);
        } else {
          Get.offAllNamed(AppRoutes.login);
        }
      }
    } else {
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        // decoration: const BoxDecoration(
        //   image: DecorationImage(
        //     image: AssetImage("assets/images/bg.png"),
        //     fit: BoxFit.cover,
        //   ),
        // ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.symmetric(horizontal: 40),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Image.asset(
                "assets/images/logo.png",
                height: 120,
              ),
            ),
            const SizedBox(height: 40),

            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("🇮🇳 ", style: TextStyle(fontSize: 20)),
                Text(
                  "Made with ",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                Icon(Icons.favorite, color: Colors.red, size: 20),
                Text(
                  " in India",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Feature Row
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      Icon(Icons.verified_user,
                          color: Colors.green, size: 50),
                      SizedBox(height: 8),
                      Text("100% Secure",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),

                  /// Cloud Backup
                  Column(
                    children: [
                      Icon(Icons.cloud_upload,
                          color: Colors.blueAccent, size: 50),
                      SizedBox(height: 8),
                      Text("Cloud Backup",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
