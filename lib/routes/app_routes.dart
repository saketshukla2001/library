import 'package:get/get.dart';
import 'package:library_managment/screen/libraryDetails/add_hall_screen.dart';
import 'package:library_managment/screen/locker/create_locker.dart';
import 'package:library_managment/screen/locker/locker_list_screen.dart';

import '../screen/auth/login_screen.dart';
import '../screen/auth/signup_screen.dart';
import '../screen/bottomNavBar/bottom_nav_bar.dart';
import '../screen/home/home_screen.dart';
import '../screen/libraryDetails/library_info_screen.dart';
import '../screen/locker/create_locker_list_screen.dart';
import '../screen/notidication/notification_screen.dart';
import '../screen/onboarding/onboarding_first_screen.dart';
import '../screen/onboarding/onboarding_main.dart';
import '../screen/onboarding/onboarding_second_screen.dart';
import '../screen/onboarding/onboarding_third_screen.dart';
import '../screen/seatManagement/seat_managment_screen.dart';
import '../screen/sideBar/sidebar_screen.dart';
import '../screen/splash/splash_screen.dart';
import '../screen/student/add_student_screen.dart';
import '../screen/subscription/subscription_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding1 = '/onboarding1';
  static const String onboarding2 = '/onboarding2';
  static const String onboarding3 = '/onboarding3';
  static const String mainOnoarding = '/mainOnboarding';
  static const String login = '/login';
  static const String home = '/home';
  static const String signUp = '/signup';
  static const String addStudent = '/addStudent';
  static const String seatManagment = '/seatManagment';
  static const String sidebar = '/sidebar';
  static const String notification = '/notification';
  static const String subscription = '/subscription';
  static const String bottomNavBar = '/bottomNavBar';
  static const String libraryInfo = '/libraryInfo';
  static const String setupHall = '/setupHall';
  static const String lockerList = '/lockerList';
  static const String createLocker = '/createLocker';
  static const String getCreatedLocker = '/getCreatedLocker';



  /// ✅ Ab GetX pages ka use karenge
  static final routes = [
    GetPage(name: splash, page: () => SplashScreen()),
    GetPage(name: onboarding1, page: () => OnboardingFirstScreen()),
    GetPage(name: onboarding2, page: () => OnboardingSecondScreen()),
    GetPage(name: onboarding3, page: () => OnboardingThirdScreen()),
    GetPage(name: mainOnoarding, page: () => OnboardingMain()),
    GetPage(name: login, page: () => LoginScreen()),
    GetPage(name: home, page: () => HomeScreen()),
    GetPage(name: signUp, page: () => SignUpScreen()),
    GetPage(name: addStudent, page: () => AddStudentScreen()),
    GetPage(name: seatManagment, page: () => SeatManagementScreen()),
    GetPage(name: sidebar, page: () => SidebarScreen()),
    GetPage(name: notification, page: () => NotificationScreen()),
    GetPage(name: subscription, page: () => SubscriptionScreen()),
    GetPage(name: bottomNavBar, page: () => BottomNavBar()),
    GetPage(name: setupHall, page: () => HallSetupScreen()),
    GetPage(name: lockerList, page: () => LockerListScreen()),
    GetPage(name: createLocker, page: () => CreateLockerScreen()),
    GetPage(name: getCreatedLocker, page: () =>  CreateLockerListScreen()),


  ];
}
