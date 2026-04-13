import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:library_managment/data/controller/student/student_controller.dart';
import 'package:library_managment/screen/notidication/notification_screen.dart';
import 'package:library_managment/screen/renewStudent/renew_student.dart';
import 'package:library_managment/screen/report/report_screen.dart';
import 'package:library_managment/screen/student/student_list_screen.dart';
import '../../data/controller/dashboard/dashboard_controller.dart';
import '../../data/controller/libraryInfo/create_hall_controller.dart';
import '../../data/controller/libraryInfo/library_info_controller.dart';
import '../../data/seat_locker/seat_locker_controller.dart';
import '../../helper/header_widget.dart';
import '../bottomNavBar/bottom_nav_bar.dart';
import 'package:intl/intl.dart';
import 'package:get_storage/get_storage.dart';
import '../expiringInFiveDays/exiring_five_days_screen.dart';
import '../locker/locker_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final libraryCtrl = Get.put(LibraryInfoController());
  final DashboardController dashboardController =
      Get.put(DashboardController());
  final CreateHallController hallController = Get.put(CreateHallController());
  final StudentController studentController = Get.put(StudentController());
  final seatLockerController = Get.find<SeatLockerController>();

  final GlobalKey<RefreshIndicatorState> _refreshKey =
      GlobalKey<RefreshIndicatorState>();

  final List<Map<String, dynamic>> actions = [
    {"icon": Icons.campaign, "label": "Broadcast Notice"},
    {"icon": Icons.folder_shared, "label": "Assign Locker"},
    {"icon": Icons.autorenew, "label": "Renew Student"},
    {"icon": Icons.layers, "label": "Report"},
    {"icon": Icons.access_time, "label": "Expiring in 5 Day"},
    {"icon": Icons.people, "label": "Students"},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await dashboardController.fetchDashboard();
      await hallController.fetchHalls();
      await studentController.getAllStudents();
      if (hallController.halls.isNotEmpty) {
        final firstHall = hallController.halls.first;

        hallController.hall.value = firstHall;
        await seatLockerController.setHall(firstHall.id!);
      }
    });
  }

  Future<void> _onRefresh() async {
    try {
      await dashboardController.fetchDashboard();
      await hallController.fetchHalls();
      await studentController.getAllStudents();

      final selectedHall = hallController.hall.value;

      if (selectedHall != null) {
        await seatLockerController.setHall(selectedHall.id!);
      }
    } catch (e) {
      Get.snackbar("Refresh failed", e.toString());
    }
  }

  String formatDate(dynamic date) {
    if (date == null || date.toString().isEmpty) return "N/A";
    try {
      final parsedDate =
          date is DateTime ? date : DateTime.parse(date.toString());
      return DateFormat('dd MMM yyyy').format(parsedDate);
    } catch (e) {
      return "Invalid Date";
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        SystemNavigator.pop();
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: HeaderWidget(),
        body: Obx(() {
          final data = dashboardController.dashboard.value;

          Widget loadingOrError() {
            if (dashboardController.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (dashboardController.errorMessage.isNotEmpty) {
              return Center(
                child: Text(
                  dashboardController.errorMessage.value,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              );
            }
            if (data == null) {
              return const Center(child: Text("No dashboard data found"));
            }
            return const SizedBox.shrink();
          }

          return RefreshIndicator(
            key: _refreshKey,
            onRefresh: _onRefresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  if (data == null)
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: loadingOrError(),
                    )
                  else ...[
                    /// Banner
                    Stack(
                      children: [
                        Container(
                          margin: const EdgeInsets.all(10),
                          height: 150,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CarouselSlider(
                              options: CarouselOptions(
                                height: 150,
                                viewportFraction: 1.0,
                                autoPlay: true,
                                autoPlayInterval: const Duration(seconds: 3),
                                autoPlayAnimationDuration:
                                    const Duration(milliseconds: 800),
                                enableInfiniteScroll: true,
                              ),
                              items: [
                                "assets/images/library.jpeg",
                                "assets/images/library.jpeg",
                                "assets/images/library.jpeg",
                              ].map((imgPath) {
                                return Image.asset(
                                  imgPath,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const Positioned.fill(
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "Mahaabhyasika",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Text(
                                  "The Future of Library Management",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),

                    /// Top Cards
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GridView.builder(
                        itemCount: 8,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 85,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemBuilder: (context, index) {
                          final report = data.reports;
                          final List<Map<String, String>> reportCards = [
                            {
                              "title": "Active Members",
                              "value": "${report?.activeStudents ?? 0}"
                            },
                            {
                              "title": "Total Seats",
                              "value": "${report?.totalSeats ?? 0}"
                            },
                            {
                              "title": "Vacant Seats",
                              "value": "${report?.vacantSeats ?? 0}"
                            },
                            {
                              "title": "Available Lockers",
                              "value": "${report?.availableLockers ?? 0}"
                            },
                            {
                              "title": "Expiring (3 Days)",
                              "value": "${report?.expiringSoonCount ?? 0}"
                            },
                            {
                              "title": "Overdues",
                              "value": "${report?.expiredCount ?? 0}"
                            },
                            {
                              "title": "Booked Lockers",
                              "value": "${report?.bookedLockers ?? 0}"
                            },
                            {
                              "title": "Fees Pending",
                              "value": "${report?.feePendingStudnetCount ?? 0}"
                            },
                          ];

                          return DashboardCard(
                            title: reportCards[index]["title"]!,
                            value: reportCards[index]["value"]!,
                            highlight: true,
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// Quick Action
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Quick Action',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(8),
                      itemCount: actions.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.2,
                      ),
                      itemBuilder: (context, index) {
                        final item = actions[index];
                        return Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              final label = item["label"];

                              switch (label) {
                                case "Broadcast Notice":
                                  Get.to(() => NotificationScreen());
                                  break;
                                case "Assign Locker":
                                  Get.to(() => LockerListScreen());
                                  break;
                                case "Renew Student":
                                  Get.to(() => RenewStudent());
                                  break;
                                case "Report":
                                  Get.to(() => ReportScreen());
                                  break;
                                case "Expiring in 5 Day":
                                  Get.to(() => ExiringFiveDaysScreen());
                                  break;
                                case "Students":
                                  Get.to(() => StudentListScreen());
                                  break;
                                case "Payments":
                                  break;
                                default:
                                  Get.snackbar("Unknown Action",
                                      "No screen mapped for $label");
                              }
                            },
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(item["icon"],
                                    size: 30, color: Colors.black),
                                const SizedBox(height: 10),
                                Text(
                                  item["label"],
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    /// Quick Overview
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Quick Overview',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    _buildQuickOverview(),

                    const SizedBox(height: 8),
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Upcoming Subscription Plan Expiration',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    _buildUpcomingSubscriptions(),
                  ],
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildUpcomingSubscriptions() {
    final studentController = Get.find<StudentController>();
    final storage = GetStorage();
    final vendorData = storage.read('vendor_id');

    final dynamic vendorIdRaw =
        vendorData is Map ? vendorData['id'] : vendorData;
    final String? vendorId =
        vendorIdRaw == null ? null : vendorIdRaw.toString();

    String _formatDate(dynamic date) {
      if (date == null) return "N/A";
      try {
        if (date is String && date.isNotEmpty) {
          return DateFormat('dd MMM yyyy').format(DateTime.parse(date));
        } else if (date is DateTime) {
          return DateFormat('dd MMM yyyy').format(date);
        } else {
          return "N/A";
        }
      } catch (e) {
        return "N/A";
      }
    }

    DateTime? _parseDate(dynamic date) {
      try {
        if (date == null) return null;
        if (date is String && date.isNotEmpty) return DateTime.parse(date);
        if (date is DateTime) return date;
        return null;
      } catch (e) {
        return null;
      }
    }

    return Obx(() {
      if (studentController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (studentController.errorMessage.isNotEmpty ||
          studentController.students.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              "No upcoming subscriptions found.",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        );
      }

      final students = List.from(studentController.students);

      final filteredByVendor = (vendorId == null || vendorId.isEmpty)
          ? students
          : students.where((student) {
              final studentVendor = student.vendorId;
              final studentVendorStr =
                  studentVendor == null ? '' : studentVendor.toString();
              return studentVendorStr == vendorId;
            }).toList();

      final today = DateTime.now();
      final expiringWindowDays = 5;

      final expiringAndExpired = filteredByVendor.where((student) {
        final expiryDate = _parseDate(student.expiryDate);
        if (expiryDate == null) return false;
        final expiryOnly =
            DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
        final todayOnly = DateTime(today.year, today.month, today.day);
        final daysUntil = expiryOnly.difference(todayOnly).inDays;
        return daysUntil <= expiringWindowDays;
      }).toList();

      if (expiringAndExpired.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              "No expiring or expired subscriptions found.",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        );
      }

      expiringAndExpired.sort((a, b) {
        final dateA = _parseDate(a.expiryDate);
        final dateB = _parseDate(b.expiryDate);
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        final aOnly = DateTime(dateA.year, dateA.month, dateA.day);
        final bOnly = DateTime(dateB.year, dateB.month, dateB.day);
        return aOnly.compareTo(bOnly);
      });

      return SingleChildScrollView(
        child: Card(
          color: const Color(0xFFFFF3E0),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6.0),
                  child: Text(
                    "Expiring / Expired Subscriptions",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
                Column(
                  children: expiringAndExpired.map((student) {
                    final start = _formatDate(student.enrollmentDate);
                    final end = _formatDate(student.expiryDate);

                    final expiryDate = _parseDate(student.expiryDate);
                    int? daysUntil;
                    if (expiryDate != null) {
                      final expiryOnly = DateTime(
                          expiryDate.year, expiryDate.month, expiryDate.day);
                      final todayOnly =
                          DateTime(today.year, today.month, today.day);
                      daysUntil = expiryOnly.difference(todayOnly).inDays;
                    }

                    Widget? badge;
                    if (expiryDate == null) {
                      badge = null;
                    } else if (daysUntil != null && daysUntil < 0) {
                      badge = Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          "Expired",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    } else if (daysUntil != null &&
                        daysUntil >= 0 &&
                        daysUntil <= expiringWindowDays) {
                      final label = daysUntil == 0
                          ? "Expiring today"
                          : "Expiring in +$daysUntil days";
                      badge = Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    } else {
                      badge = null;
                    }

                    // ✅ Proper seat text (same as RenewStudent screen)
                    final seatName = student.seat?.seatName ??
                        (student.seatId != null ? "S-${student.seatId}" : "-");

                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "${student.name ?? '-'} • Seat: $seatName",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (badge != null) badge,
                            ],
                          ),
                          Text(
                            "Start: $start • End: $end",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  /// Badge Icon for AppBar
  Widget _buildBadgeIcon(IconData icon, String count) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon, color: Colors.white),
          onPressed: () {},
        ),
        Positioned(
          right: 8,
          top: 8,
          child: CircleAvatar(
            radius: 10,
            backgroundColor: Colors.green,
            child: Text(
              count,
              style: const TextStyle(color: Colors.white, fontSize: 10),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildQuickOverview() {
    final hallController = Get.find<CreateHallController>();
    final seatLockerController = Get.find<SeatLockerController>();

    DateTime? tryParseDate(dynamic raw) {
      if (raw == null) return null;
      try {
        return DateTime.parse(raw.toString()).toLocal();
      } catch (_) {
        try {
          return DateFormat('yyyy-MM-dd').parseLoose(raw.toString()).toLocal();
        } catch (_) {
          try {
            return DateFormat('dd-MM-yyyy')
                .parseLoose(raw.toString())
                .toLocal();
          } catch (_) {
            final reg = RegExp(r'(\d{4}-\d{2}-\d{2})');
            final m = reg.firstMatch(raw.toString());
            if (m != null) {
              try {
                return DateTime.parse(m.group(1)!).toLocal();
              } catch (_) {}
            }
          }
        }
      }
      return null;
    }

    DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

    return Obx(() {
      /// 🔄 LOADING
      if (hallController.isLoading.value ||
          seatLockerController.isSeatsLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      /// ❌ NO HALLS
      if (hallController.halls.isEmpty) {
        return const Center(child: Text("No hall data available"));
      }

      final hall = hallController.hall.value;
      if (hall == null) {
        return const Center(child: Text("No hall selected"));
      }

      final now = DateTime.now();
      final todayOnly = dateOnly(now);

      /// 🪑 SEATS (COPY + SORT)
      final hallSeats = [...seatLockerController.seats];

      /// 🔥 SORT BY SEAT NUMBER (S-1, S-2, S-10)
      hallSeats.sort((a, b) {
        final aNum =
            int.tryParse(a.seatName.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        final bNum =
            int.tryParse(b.seatName.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        return aNum.compareTo(bNum);
      });

      final int totalSeats = hallSeats.length;
      int occupiedCount = 0;
      int expiringTodayCount = 0;

      for (var seat in hallSeats) {
        if (seat.isOccupied) occupiedCount++;

        final parsed = tryParseDate(seat.expiryDate);
        if (parsed == null) continue;

        final expiryOnly = dateOnly(parsed);

        final todayOnly = dateOnly(DateTime.now());
        final fiveDaysLater = todayOnly.add(const Duration(days: 5));

        if ((expiryOnly.isAtSameMomentAs(todayOnly) ||
                expiryOnly.isAfter(todayOnly)) &&
            (expiryOnly.isAtSameMomentAs(fiveDaysLater) ||
                expiryOnly.isBefore(fiveDaysLater))) {
          expiringTodayCount++;
        }
      }

      final vacantCount = (totalSeats - occupiedCount).clamp(0, totalSeats);

      return Card(
        color: const Color(0xFFFFF3E0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              /// 📊 STATS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStat("Occupied", occupiedCount.toString()),
                  _buildStat("Vacant", vacantCount.toString()),
                  _buildStat("Expiring", expiringTodayCount.toString()),
                  _buildStat("Total Seats", totalSeats.toString()),
                ],
              ),

              const SizedBox(height: 16),

              /// 🏛 HALL DROPDOWN
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: hall.id,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down),
                    items: hallController.halls.map((h) {
                      return DropdownMenuItem<int>(
                        value: h.id,
                        child: Text(
                          h.hallName ?? "Unnamed Hall",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (int? hallId) {
                      if (hallId == null) return;

                      final selected = hallController.halls
                          .firstWhere((h) => h.id == hallId);

                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        hallController.hall.value = selected;
                        seatLockerController.setHall(hallId);
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 16),

              /// 🪑 SEAT GRID
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: hallSeats.map((seat) {
                  bool isExpiringToday = false;

                  bool isExpiringSoon =
                      false; // 👈 har seat ke liye reset karna

// ❗ Sirf occupied seats jinki expiry date hai, unko hi check karo
                  if (seat.isOccupied &&
                      seat.expiryDate != null &&
                      seat.expiryDate!.isNotEmpty) {
                    final parsed = tryParseDate(seat.expiryDate);

                    if (parsed != null) {
                      final expiryOnly = dateOnly(parsed);
                      final todayOnly = dateOnly(DateTime.now());
                      final fiveDaysLater =
                          todayOnly.add(const Duration(days: 5));

                      // ✅ aaj se next 5 days ke andar expire?
                      final isAfterOrToday =
                          expiryOnly.isAtSameMomentAs(todayOnly) ||
                              expiryOnly.isAfter(todayOnly);
                      final isBeforeOrOnLimit =
                          expiryOnly.isAtSameMomentAs(fiveDaysLater) ||
                              expiryOnly.isBefore(fiveDaysLater);

                      if (isAfterOrToday && isBeforeOrOnLimit) {
                        isExpiringSoon = true;
                      }
                    }
                  }

                  Color seatColor;
                  if (isExpiringSoon) {
                    seatColor = Colors
                        .orange; // 🟠 sirf wahi seats jinki expiry 5 din me hai
                  } else if (seat.isOccupied) {
                    seatColor =
                        Colors.red; // 🔴 occupied but expiry door ya null
                  } else {
                    seatColor = Colors.green; // 🟢 available
                  }

                  return Container(
                    width: 50,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: seatColor,
                      borderRadius: BorderRadius.circular(8),
                      border: seat.isOccupied
                          ? Border.all(color: Colors.white, width: 2)
                          : null,
                    ),
                    child: Text(
                      seat.seatName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 8,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 20),

              /// 🧾 LEGEND
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 10,
                children: const [
                  _LegendDot(color: Colors.green, label: "GREEN = Available"),
                  _LegendDot(color: Colors.orange, label: "ORANGE = Expiring"),
                  _LegendDot(color: Colors.red, label: "RED = Occupied"),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildStat(String title, String value) {
    return Column(
      children: [
        Text(title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black)),
        ),
      ],
    );
  }

  Color _getSeatColor(String status) {
    switch (status) {
      case "green":
        return Colors.green;
      case "red":
        return Colors.red;
      case "orange":
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.circle, size: 12, color: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final bool highlight;
  final bool lightBlue;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    this.highlight = false,
    this.lightBlue = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: highlight
            ? Colors.orange.shade50
            : lightBlue
                ? Colors.blue.shade50
                : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54)),
          const SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: highlight ? Colors.black : Colors.black,
              )),
        ],
      ),
    );
  }
}
