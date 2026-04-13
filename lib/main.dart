import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:library_managment/routes/app_routes.dart';
import 'app_binding.dart';
import 'helper/internet_checker.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Background Notification: ${message.notification?.title}");
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  AppBinding.init();

  const AndroidInitializationSettings initializationSettingsAndroid =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings initializationSettings =
      InitializationSettings(android: initializationSettingsAndroid);

  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  FirebaseMessaging messaging = FirebaseMessaging.instance;

  await messaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
  );

  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    print("🔥 FOREGROUND NOTIFICATION");

    final title = message.notification?.title ?? "Notification";
    final body = message.notification?.body ?? "";

    // ✅ ALWAYS SHOW LOCAL NOTIFICATION
    await flutterLocalNotificationsPlugin.show(
      message.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'default_channel',
          'Default Notifications',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          icon: '@drawable/app_icon',
        ),
      ),
    );
  });

  // FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
  //   print("🔥 FOREGROUND NOTIFICATION");
  //
  //   if (message.notification != null) {
  //     await flutterLocalNotificationsPlugin.show(
  //       message.hashCode,
  //       message.notification!.title,
  //       message.notification!.body,
  //       const NotificationDetails(
  //         android: AndroidNotificationDetails(
  //           'default_channel',
  //           'Default Notifications',
  //           importance: Importance.max,
  //           priority: Priority.high,
  //           icon: '@mipmap/ic_launcher',
  //         ),
  //       ),
  //     );
  //
  //     Get.rawSnackbar(
  //       snackPosition: SnackPosition.TOP,
  //       backgroundColor: Colors.transparent,
  //       margin: const EdgeInsets.all(10),
  //       duration: const Duration(seconds: 4),
  //       messageText: Container(
  //         decoration: BoxDecoration(
  //           color: Colors.white.withOpacity(0.95),
  //           borderRadius: BorderRadius.circular(12),
  //           boxShadow: [
  //             BoxShadow(
  //               color: Colors.black.withOpacity(0.15),
  //               blurRadius: 10,
  //               offset: const Offset(0, 4),
  //             )
  //           ],
  //         ),
  //         padding: const EdgeInsets.all(12),
  //         child: Row(
  //           children: [
  //             Image.asset(
  //               "assets/images/logo.png",
  //               height: 35,
  //               width: 35,
  //             ),
  //             const SizedBox(width: 10),
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text(
  //                     message.notification!.title ?? "Notification",
  //                     style: const TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 14,
  //                         color: Colors.black),
  //                   ),
  //                   const SizedBox(height: 3),
  //                   Text(
  //                     message.notification!.body ?? "",
  //                     style:
  //                         const TextStyle(fontSize: 13, color: Colors.black87),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ),
  //     );
  //   }
  // });

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    print("Notification clicked");
  });

  String? token = await messaging.getToken();
  print("FCM TOKEN: $token");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Mahaabhyasika',
          initialRoute: AppRoutes.splash,
          getPages: AppRoutes.routes,
          builder: (context, widget) {
            return Stack(
              children: [
                widget!,
                ValueListenableBuilder<bool>(
                  valueListenable: InternetChecker().isConnected,
                  builder: (context, isConnected, _) {
                    if (isConnected) return const SizedBox.shrink();

                    return Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        bottom: false,
                        child: Container(
                          color: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: const Center(
                            child: Text(
                              "No Internet Connection",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }
}
