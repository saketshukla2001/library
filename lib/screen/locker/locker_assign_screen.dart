import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:library_managment/utils/colors.dart';
import 'package:library_managment/data/controller/student/student_controller.dart';
import 'package:library_managment/data/controller/libraryInfo/create_hall_controller.dart';
import 'package:library_managment/data/seat_locker/seat_locker_controller.dart';
import 'package:library_managment/data/seat_locker/LockerModel.dart';

class LockerAssignScreen extends StatefulWidget {
  const LockerAssignScreen({super.key});

  @override
  State<LockerAssignScreen> createState() => _LockerAssignScreenState();
}

class _LockerAssignScreenState extends State<LockerAssignScreen> {
  /// 🔥 Reuse existing controller
  final SeatLockerController seatLockerController =
      Get.find<SeatLockerController>();
  final CreateHallController hallController = Get.put(CreateHallController());
  final StudentController studentController = Get.put(StudentController());

  final box = GetStorage();
  final _formKey = GlobalKey<FormState>();

  int? selectedHallId;
  int? selectedLockerId;
  int? selectedStudentId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // 1️⃣ Fetch halls
      await hallController.fetchHalls();

      // 2️⃣ Auto select first hall + load lockers
      if (hallController.halls.isNotEmpty) {
        final firstHall = hallController.halls.first;
        setState(() {
          selectedHallId = firstHall.id;
        });
        await seatLockerController.setHall(firstHall.id!);
      }

      // 3️⃣ Fetch students
      await studentController.getAllStudents();
    });
  }

  void _onHallChanged(int? hallId) async {
    if (hallId == null) return;

    setState(() {
      selectedHallId = hallId;
      selectedLockerId = null;
    });

    await seatLockerController.setHall(hallId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Assign Locker"),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Obx(() {
        if (hallController.isLoading.value ||
            seatLockerController.isLockersLoading.value ||
            studentController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final halls = hallController.halls;
        if (halls.isEmpty) {
          return const Center(child: Text("No halls found"));
        }

        final vendorFilter = box.read('vendor_id')?.toString();

        /// 🔥 LOCKERS (hall-wise already, just vendor filter)
        List<LockerModel> lockers = seatLockerController.lockers.where((l) {
          if (vendorFilter == null || vendorFilter.isEmpty) return true;
          return l.vendorId?.toString() == vendorFilter;
        }).toList();

        /// 🔢 SORT NUMERICALLY (A-1, A-2, A-10)
        lockers.sort((a, b) {
          final aNum =
              int.tryParse(a.lockerNumber.replaceAll(RegExp(r'[^0-9]'), '')) ??
                  0;
          final bNum =
              int.tryParse(b.lockerNumber.replaceAll(RegExp(r'[^0-9]'), '')) ??
                  0;
          return aNum.compareTo(bNum);
        });

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🏛 HALL
                DropdownButtonFormField<int>(
                  value: selectedHallId,
                  decoration: const InputDecoration(labelText: "Select Hall"),
                  items: halls.map((h) {
                    return DropdownMenuItem<int>(
                      value: h.id,
                      child: Text(h.hallName ?? "Unnamed Hall"),
                    );
                  }).toList(),
                  onChanged: _onHallChanged,
                  validator: (v) => v == null ? "Required" : null,
                ),

                const SizedBox(height: 16),

                /// 👤 STUDENT
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  value: selectedStudentId,
                  decoration: const InputDecoration(
                    labelText: "Select Student",
                    border: OutlineInputBorder(),
                  ),
                  dropdownColor: Colors.white,
                  items: studentController.students
                      .where((s) =>
                          vendorFilter == null ||
                          vendorFilter.isEmpty ||
                          s.vendorId?.toString() == vendorFilter)
                      .map((student) {
                    return DropdownMenuItem<int>(
                      value: student.id,
                      child: Text(
                        "${student.name ?? 'Unknown'} (${student.phone ?? '-'})",
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => selectedStudentId = v),
                  validator: (v) => v == null ? "Please select student" : null,
                ),

                const SizedBox(height: 20),

                const Text(
                  "Select Locker",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                if (lockers.isEmpty)
                  const Center(child: Text("No lockers available"))
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: lockers.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                    ),
                    itemBuilder: (context, index) {
                      final locker = lockers[index];
                      final bool isBooked = locker.isBooked == true;
                      final bool isSelected = selectedLockerId == locker.id;

                      Color color;
                      if (isBooked) {
                        color = Colors.red;
                      } else if (isSelected) {
                        color = Colors.blue;
                      } else {
                        color = Colors.green;
                      }

                      return GestureDetector(
                        onTap: isBooked
                            ? null
                            : () {
                                setState(() {
                                  selectedLockerId = locker.id;
                                });
                                debugPrint(
                                    "🧳 Selected Locker ID: ${locker.id}");
                              },
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                            border: isBooked
                                ? Border.all(color: Colors.white, width: 2)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                locker.lockerNumber,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                              if (isBooked)
                                const Text(
                                  "Booked",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                SizedBox(
                  width: double.infinity,
                  child: Obx(() {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: studentController.isLoading.value
                          ? null
                          : () async {
                        if (!_formKey.currentState!.validate() ||
                            selectedStudentId == null ||
                            selectedLockerId == null) {
                          Get.snackbar(
                            "Error",
                            "Please select student & locker",
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                          return;
                        }

                        final vendorId =
                            GetStorage().read("vendor_id")?.toString() ?? "";

                        if (vendorId.isEmpty) {
                          Get.snackbar(
                            "Error",
                            "Vendor not found",
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                          return;
                        }


                        final success = await studentController.assignLocker(
                          studentId: selectedStudentId!,
                          lockerId: selectedLockerId!,
                          vendorId: vendorId,
                        );

                        if (success) {
                          Get.snackbar(
                            "Success",
                            "Locker assigned successfully",
                            backgroundColor: Colors.green,
                            colorText: Colors.white,
                          );

                          // Optional: refresh lockers + go back
                          await seatLockerController.refreshAll();
                          Get.back();
                        } else {
                          Get.snackbar(
                            "Error",
                            studentController.errorMessage.value,
                            backgroundColor: Colors.red,
                            colorText: Colors.white,
                          );
                        }
                      },
                      child: studentController.isLoading.value
                          ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.black,
                        ),
                      )
                          : const Text(
                        "Assign Locker",
                        style: TextStyle(fontSize: 16, color: Colors.black),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 44),
              ],
            ),
          ),
        );
      }),
    );
  }
}
