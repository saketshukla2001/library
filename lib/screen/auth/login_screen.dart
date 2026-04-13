import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/data/admin/admin_controller.dart';
import 'package:library_managment/data/controller/auth/login_controller.dart';
import 'package:library_managment/screen/libraryDetails/library_info_screen.dart';
import 'package:library_managment/utils/colors.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/controller/status/completion_status_controller.dart';
import '../../data/service/status/completion_status_service.dart';
import '../../routes/app_routes.dart';
import 'package:flutter/services.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AdminController adminController = Get.put(AdminController());
  bool isPasswordVisible = false;
  bool rememberMe = false;
  bool isMember = false;

  final LoginController loginController = Get.put(LoginController());
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    adminController.fetchAdminProfile();
  }

  void showContactAdminPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.admin_panel_settings, color: Colors.blue),
              const SizedBox(width: 8),
              const Text(
                "Contact Admin",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Obx(() {
            if (adminController.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
            final data = adminController.adminData.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "For password updates, please contact your admin using the details below:",
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.phone, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () =>
                            launchUrl(Uri.parse("tel: ${data?.phone}")),
                        child: Text(
                          data!.phone,
                          style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.email, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () =>
                            launchUrl(Uri.parse("mailto:${data.supportEmail}")),
                        child: Text(
                          data.supportEmail,
                          style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// Background image

          Container(
            height: MediaQuery.of(context).size.height * 0.4,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/login.jpg"),
                fit: BoxFit.cover,
              ),
            ),
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), // blur amount
                child: Container(
                  color: Colors.black.withOpacity(0), // transparency maintain
                ),
              ),
            ),
          ),

          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Image.asset(
                  "assets/images/logo.png",
                  height: 60,
                ),
                const SizedBox(height: 10),
                const Text(
                  "Welcome back! Login",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          /// White curved container
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.65,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
              margin: EdgeInsets.only(top: 40),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Email
                    Form(
                      key: _formKey,
                      child: TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(50),
                        ],
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.person_outline),
                          hintText: "Email / Mobile no.",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Email or Mobile number is required";
                          }

                          final emailRegex = RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          );

                          final mobileRegex = RegExp(r'^[0-9]{10}$');

                          if (!emailRegex.hasMatch(value.trim()) &&
                              !mobileRegex.hasMatch(value.trim())) {
                            return "Enter a valid Email or 10-digit Mobile number";
                          }

                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Password
                    TextField(
                      controller: passwordController,
                      obscureText: !isPasswordVisible,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline),
                        hintText: "Password",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Remember me + Member
                    Row(
                      children: [
                        Checkbox(
                          value: rememberMe,
                          onChanged: (value) =>
                              setState(() => rememberMe = value!),
                        ),
                        const Text("Remember me",
                            style: TextStyle(color: Colors.red)),
                        const Spacer(),
                        // Checkbox(
                        //   value: isMember,
                        //   onChanged: (value) =>
                        //       setState(() => isMember = value!),
                        // ),
                        // const Text("I'm Member",
                        //     style: TextStyle(color: Colors.red)),
                      ],
                    ),

                    const SizedBox(height: 15),

                    // Login Button
                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: loginController.isLoading.value
                              ? null
                              : () async {
                                  final email = emailController.text.trim();
                                  final password =
                                      passwordController.text.trim();

                                  if (email.isEmpty || password.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            "Please fill email and password"),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                    return;
                                  }

// Regex
                                  final emailRegex = RegExp(
                                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                                  final mobileRegex = RegExp(r'^[0-9]{10}$');

// Validation
                                  if (!emailRegex.hasMatch(email) &&
                                      !mobileRegex.hasMatch(email)) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            "Enter a valid Email or 10-digit Mobile number"),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                    return;
                                  }

                                  await loginController.login(email, password);
                                  final libName =
                                      loginController.libraryName.value;
                                  if (loginController.token.isNotEmpty) {
                                    final completionController = Get.put(
                                      CompletionStatusController(
                                        service: CompletionStatusService(),
                                        libraryName: libName,
                                      ),
                                    );
                                    await completionController
                                        .loadCompletionStatus();
                                  } else {
                                    print(
                                        "Error : ${loginController.message.value}");
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content:
                                            Text(loginController.message.value),
                                        backgroundColor: Colors.black,
                                      ),
                                    );
                                  }
                                },
                          child: const Text(
                            "Login Now",
                            style: TextStyle(fontSize: 18, color: Colors.black),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: () {
                        showContactAdminPopup(context);
                      },
                      child: const Text(
                        "Forgot Password ?",
                        style: TextStyle(color: Colors.redAccent),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Divider OR
                    Row(
                      children: const [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text("OR"),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Register
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don’t have an account ? "),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, AppRoutes.signUp);
                          },
                          child: const Text(
                            "Register now",
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),

          // Logo + Title
        ],
      ),
    );
  }
}
