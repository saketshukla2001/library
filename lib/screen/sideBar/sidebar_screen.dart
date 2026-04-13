import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/screen/libraryDetails/library_info_screen.dart';
import 'package:library_managment/screen/sideBar/edit_profile_screen.dart';
import 'package:library_managment/utils/colors.dart';
import '../../data/controller/auth/login_controller.dart';
import '../../data/controller/libraryInfo/library_info_controller.dart';
import '../../routes/app_routes.dart';
import '../../utils/app_constant.dart';
import '../bottomNavBar/bottom_nav_bar.dart';
import '../employee/create_employee.dart';
import '../employee/employee_list.dart';
import '../libraryDetails/editLibrary/edit_library_screen.dart';

class SidebarScreen extends StatefulWidget {
  const SidebarScreen({super.key});

  @override
  State<SidebarScreen> createState() => _SidebarScreenState();
}

class _SidebarScreenState extends State<SidebarScreen> {
  final loginController = Get.put(LoginController(), permanent: true);
  final libraryCtrl = Get.put(LibraryInfoController());

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      libraryCtrl.fetchLibraries();
    });
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Text(
            "Confirm Logout",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text("Are you sure you want to logout?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                "Cancel",
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                loginController.clearToken();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                );
              },
              child: const Text(
                "Logout",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ================= HEADER (Profile + Library Info) =================
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            color: Colors.white,
            child: Obx(() {
              if (libraryCtrl.isLoading.value) {
                return const Row(
                  children: [
                    CircleAvatar(
                        radius: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 10),
                    Text("Loading...", style: TextStyle(color: Colors.black54)),
                  ],
                );
              }

              if (libraryCtrl.libraries.isEmpty) {
                return const Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundImage:
                          NetworkImage("https://via.placeholder.com/150"),
                    ),
                    SizedBox(width: 10),
                    Text("No Library Found",
                        style: TextStyle(color: Colors.black54)),
                  ],
                );
              }

              final lib = libraryCtrl.libraries.first;

              final imageUrl = (lib.logo != null && lib.logo!.isNotEmpty)
                  ? "${AppConstat.baseUrl}${lib.logo!}"
                  : "https://via.placeholder.com/150";

              final vendor = lib.vendor; // 👈 VendorModel? (nullable-safe)

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔹 PROFILE IMAGE
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: NetworkImage(imageUrl),
                  ),

                  const SizedBox(width: 10),

                  // 🔹 RIGHT SIDE
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // NAME
                        Text(
                          vendor?.fullName ?? "User Name",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 2),

                        // EMAIL
                        Text(
                          vendor?.email ?? "",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),

                        const SizedBox(height: 8),

                        // 🔥 CARD
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 🔹 TITLE
                              RichText(
                                text: TextSpan(
                                  style: const TextStyle(color: Colors.black),
                                  children: [
                                    const TextSpan(
                                      text: "Library Info: ",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                    TextSpan(
                                      text: lib.libraryName,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 3),

                              // CITY
                              Text(
                                lib.city,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),

                              const SizedBox(height: 5),

                              // CURRENT PLAN
                              Row(
                                children: [
                                  const Text(
                                    "Current Plan: ",
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12),
                                  ),
                                  Text(
                                    lib.vendor?.subscription?.title ??
                                        "No Plan",
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 3),

                              // PLAN STATUS
                              Row(
                                children: [
                                  const Text(
                                    "Plan Status: ",
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12),
                                  ),
                                  Text(
                                    (lib.vendor?.subscription?.isActive == true)
                                        ? "Active"
                                        : "Inactive",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color:
                                          (lib.vendor?.subscription?.isActive ==
                                                  true)
                                              ? Colors.green
                                              : Colors.red,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 3),

                              // EXPIRY
                              Row(
                                children: [
                                  const Text(
                                    "Expiry Date: ",
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12),
                                  ),
                                  Text(
                                    lib.vendor?.subscriptionExpiryAt != null
                                        ? formatPrettyDate(
                                            lib.vendor!.subscriptionExpiryAt!)
                                        : "No Expiry",
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),

          const SizedBox(height: 8),

          // ================= MENU LIST =================
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Edit Profile"),
            onTap: () {
              Get.to(() => EditProfileScreen());
            },
          ),
          _divider(),

          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text("Edit Library Info"),
            onTap: () {
              Get.to(() => EditLibraryScreen());
            },
          ),
          _divider(),

          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text("Notification"),
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.notification);
            },
          ),
          _divider(),

          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text("Locker"),
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.lockerList);
            },
          ),
          _divider(),

          ListTile(
            leading: const Icon(Icons.subscriptions),
            title: const Text("Subscription"),
            onTap: () {
              Navigator.pushNamed(context, AppRoutes.subscription);
            },
          ),
          _divider(),

          ListTile(
            leading: const Icon(Icons.people),
            title: const Text("Employee"),
            onTap: () {
              Get.to(() => EmployeeListScreen());
            },
          ),
          _divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: () => _showLogoutDialog(context),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Container(
      color: Colors.grey,
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 20),
    );
  }

  String formatPrettyDate(DateTime dt) {
    final d = dt.toLocal();
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];

    return "${d.day.toString().padLeft(2, '0')} "
        "${months[d.month - 1]} "
        "${d.year}";
  }
}
