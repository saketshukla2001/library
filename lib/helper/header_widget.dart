import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/screen/bottomNavBar/bottom_nav_bar.dart';
import 'package:library_managment/screen/notidication/notification_screen.dart';
import 'package:library_managment/screen/notification/notification_list_screen.dart';
import 'package:library_managment/screen/notification/notification_screen.dart';
import 'package:library_managment/utils/app_constant.dart';
import '../data/controller/libraryInfo/library_info_controller.dart';

class HeaderWidget extends StatefulWidget implements PreferredSizeWidget {
  const HeaderWidget({super.key});

  @override
  State<HeaderWidget> createState() => _HeaderWidgetState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _HeaderWidgetState extends State<HeaderWidget> {
  final libraryCtrl = Get.put(LibraryInfoController());

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      libraryCtrl.fetchLibraries();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 2,
      backgroundColor: Colors.white,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      title: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Obx(() {
              if (libraryCtrl.isLoading.value) {
                return const Row(
                  children: [
                    CircleAvatar(
                        radius: 18, child: CircularProgressIndicator()),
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
              final imageUrl = lib.logo != null && lib.logo!.isNotEmpty
                  ? "${AppConstat.baseUrl}${lib.logo!}"
                  : "https://via.placeholder.com/150";

              return Row(
                children: [
                  InkWell(
                    onTap: () => Get.to(() => BottomNavBar(initialIndex: 3)),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundImage: NetworkImage(imageUrl),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lib.libraryName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        lib.city,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ],
        ),
      ),
      actions: [
        _iconButton(Icons.notifications_none, onTap: () {
          Get.to(() => NotificationListScreen());
        }),
        // CircleAvatar(
        //   backgroundColor: const Color(0xFFF5F5F5),
        //   radius: 18,
        //   child: Image.asset('assets/images/aarow.png', width: 20),
        // ),
        const SizedBox(width: 10),
      ],
    );
  }

  static Widget _iconButton(IconData icon, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: CircleAvatar(
          backgroundColor: const Color(0xFFFFF3E0),
          radius: 23,
          child: Icon(icon, size: 20, color: Colors.grey.shade700),
        ),
      ),
    );
  }
}
