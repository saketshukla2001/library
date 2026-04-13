import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/data/controller/plan/get_plan_controller.dart';
import 'package:library_managment/data/controller/student/student_controller.dart';
import 'package:library_managment/screen/student/review_details_screen.dart';
import 'package:library_managment/utils/colors.dart';

import '../../data/controller/libraryInfo/create_hall_controller.dart';
import '../../data/seat_locker/seat_locker_controller.dart';

class SeatSelectionScreen extends StatefulWidget {
  final Map<String, dynamic> studentData;
  final VoidCallback? onNext;
  final VoidCallback? onBack;

  const SeatSelectionScreen({
    super.key,
    this.onNext,
    this.onBack,
    required this.studentData,
  });

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final CreateHallController hallController = Get.put(CreateHallController());
  final GetPlanController getPlanController = Get.put(GetPlanController());
  final StudentController studentController = Get.put(StudentController());
  final SeatLockerController seatLockerController =
      Get.put(SeatLockerController());

  final TextEditingController startDateController = TextEditingController();
  final TextEditingController expiryDateController = TextEditingController();

  String? selectedHall;
  String? selectedSeat;
  int? selectedHallId;
  int? selectedSeatId;
  String? selectedSeatName;
  int? selectedLockerId;
  String? selectedLockerNumber;

  dynamic selectedPlan;

  Future<void> _pickStartDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedStartDate = picked;

        // Set start date text
        startDateController.text =
        "${picked.day.toString().padLeft(2, '0')}/"
            "${picked.month.toString().padLeft(2, '0')}/"
            "${picked.year}";

        // Auto set expiry date = start date + 1 day
        final nextDay = picked.add(const Duration(days: 1));
        expiryDateController.text =
        "${nextDay.day.toString().padLeft(2, '0')}/"
            "${nextDay.month.toString().padLeft(2, '0')}/"
            "${nextDay.year}";
      });
    }
  }

  Future<void> _pickExpiryDate() async {
    // If start date not selected, show today + 1 as default base
    final DateTime baseDate =
    selectedStartDate != null ? selectedStartDate!.add(const Duration(days: 1)) : DateTime.now().add(const Duration(days: 1));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: baseDate,
      firstDate: baseDate,
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        expiryDateController.text =
        "${picked.day.toString().padLeft(2, '0')}/"
            "${picked.month.toString().padLeft(2, '0')}/"
            "${picked.year}";
      });
    }
  }
  DateTime? selectedStartDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await hallController.fetchHalls();

      if (hallController.halls.isNotEmpty) {
        final firstHall = hallController.halls.first;

        setState(() {
          selectedHall = firstHall.hallName;
          selectedHallId = firstHall.id;
        });

        await seatLockerController.setHall(firstHall.id);
      }

      await getPlanController.fetchPlans();
      await studentController.getAllStudents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: const Text(
          "Seat & Plan",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
      ),
      body: Obx(() {
        if (hallController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (hallController.halls.isEmpty) {
          return const Center(child: Text("No Hall Found"));
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// -------------------- HALL TABS --------------------
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: hallController.halls.map((hall) {
                      final isSelected = selectedHallId == hall.id;

                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(hall.hallName),
                          selected: isSelected,
                          selectedColor: Colors.blue,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black,
                          ),
                          onSelected: (_) async {
                            setState(() {
                              selectedHall = hall.hallName;
                              selectedHallId = hall.id;
                              selectedSeatId = null;
                              selectedSeatName = null;
                              selectedLockerId = null;
                              selectedLockerNumber = null;
                            });

                            await seatLockerController.setHall(hall.id);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                /// -------------------- LEGEND --------------------
                Row(
                  children: const [
                    LegendItem(color: Colors.green, label: "Available"),
                    SizedBox(width: 12),
                    LegendItem(color: Colors.red, label: "Occupied"),
                    SizedBox(width: 12),
                    LegendItem(color: Colors.blue, label: "Selected"),
                  ],
                ),

                const SizedBox(height: 20),

                /// -------------------- SEATS GRID --------------------
              Obx(() {
                if (seatLockerController.isSeatsLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (seatLockerController.seats.isEmpty) {
                  return const Center(child: Text("No seats found"));
                }

                // 🔹 COPY + SORT (IMPORTANT)
                final sortedSeats = [...seatLockerController.seats];

                sortedSeats.sort((a, b) {
                  // Example: A-41 → 41
                  final aNum = int.tryParse(a.seatName.split('-').last) ?? 0;
                  final bNum = int.tryParse(b.seatName.split('-').last) ?? 0;
                  return aNum.compareTo(bNum);
                });

                return GridView.builder(
                  itemCount: sortedSeats.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1, // 🔥 proper square alignment
                  ),
                  itemBuilder: (context, index) {
                    final seat = sortedSeats[index];

                    Color color;
                    if (seat.isOccupied) {
                      color = Colors.red;
                    } else if (selectedSeatId == seat.id) {
                      color = Colors.blue;
                    } else {
                      color = Colors.green;
                    }

                    return GestureDetector(
                      onTap: seat.isOccupied
                          ? null
                          : () {
                        setState(() {
                          selectedSeatId = seat.id;
                          selectedSeatName = seat.seatName;
                          selectedSeat = seat.seatName;
                        });

                        debugPrint("🪑 Seat ID: ${seat.id}");
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          seat.seatName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),


              const SizedBox(height: 24),

                /// -------------------- LOCKERS TITLE --------------------
                const Text(
                  "Lockers",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 12),

                /// -------------------- LOCKERS GRID --------------------
              Obx(() {
                if (seatLockerController.isLockersLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (seatLockerController.lockers.isEmpty) {
                  return const Center(child: Text("No lockers found"));
                }

                // 🔹 COPY + SORT lockers
                final sortedLockers = [...seatLockerController.lockers];

                sortedLockers.sort((a, b) {
                  // Example: A-41 → 41
                  final aNum = int.tryParse(a.lockerNumber.split('-').last) ?? 0;
                  final bNum = int.tryParse(b.lockerNumber.split('-').last) ?? 0;
                  return aNum.compareTo(bNum);
                });

                return GridView.builder(
                  itemCount: sortedLockers.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1, // 🔥 perfect alignment
                  ),
                  itemBuilder: (context, index) {
                    final locker = sortedLockers[index];

                    Color color;
                    if (locker.isBooked) {
                      color = Colors.red;
                    } else if (selectedLockerId == locker.id) {
                      color = Colors.blue;
                    } else {
                      color = Colors.green;
                    }

                    return GestureDetector(
                      onTap: locker.isBooked
                          ? null
                          : () {
                        setState(() {
                          selectedLockerId = locker.id;
                          selectedLockerNumber = locker.lockerNumber;
                        });

                        debugPrint("🧳 Locker ID: ${locker.id}");
                      },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          locker.lockerNumber,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),


              const SizedBox(height: 24),

                /// -------------------- START DATE --------------------
                TextField(
                  controller: startDateController,
                  readOnly: true,
                  onTap: _pickStartDate,
                  decoration: InputDecoration(
                    labelText: "Start Date *",
                    hintText: "DD/MM/YYYY",
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                /// -------------------- EXPIRY DATE --------------------
                TextField(
                  controller: expiryDateController,
                  readOnly: true,
                  onTap: _pickExpiryDate,
                  decoration: InputDecoration(
                    labelText: "Expiry Date *",
                    hintText: "DD/MM/YYYY",
                    prefixIcon: const Icon(Icons.event_busy),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                /// -------------------- PLANS --------------------
                Obx(() {
                  if (getPlanController.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (getPlanController.subscriptionPlans.isEmpty) {
                    return const Center(child: Text("No plans available"));
                  }

                  return Column(
                    children: getPlanController.subscriptionPlans.map((plan) {
                      final isSelected = selectedPlan == plan;

                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color:
                                isSelected ? Colors.blue : Colors.grey.shade300,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            Text(plan.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            Text("₹ ${plan.price}"),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  selectedPlan = plan;
                                });
                              },
                              child: const Text("Choose Plan"),
                            )
                          ],
                        ),
                      );
                    }).toList(),
                  );
                }),

                const SizedBox(height: 24),

                /// -------------------- NEXT BUTTON --------------------
                ElevatedButton(
                  onPressed: () {
                    if (selectedSeatId == null || selectedPlan == null) {
                      Get.snackbar(
                        "Incomplete",
                        "Please select seat & plan",
                        backgroundColor: Colors.red,
                        colorText: Colors.white,
                      );
                      return;
                    }

                    final dataToSend = {
                      "student": widget.studentData,
                      "hall_id": selectedHallId,
                      "hallName": selectedHall,
                      "seat_id": selectedSeatId,
                      "seat": selectedSeatName,

                      // 👇 yahan fix
                      "locker_id": (selectedLockerId == null || selectedLockerId.toString().isEmpty)
                          ? null
                          : selectedLockerId,

                      "locker_number": selectedLockerNumber,
                      "planName": selectedPlan.name,
                      "planPrice": selectedPlan.price,
                      "enrollment_date": startDateController.text.isNotEmpty
                          ? startDateController.text
                          : "N/A",
                      "expiry_date": expiryDateController.text.isNotEmpty
                          ? expiryDateController.text
                          : "N/A",
                    };

                    print('Seat Data: $dataToSend');

                    Get.to(() => ReviewDetailsScreen(
                          reviewData: dataToSend,
                        ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text(
                    "Next",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

/// -------------------- LEGEND WIDGET --------------------
class LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const LegendItem({
    super.key,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 14, height: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
