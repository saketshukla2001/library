import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:library_managment/utils/colors.dart';
import 'package:library_managment/screen/locker/locker_assign_screen.dart';
import 'package:library_managment/utils/locker_list_shimmer.dart';
import '../../data/controller/locker/locker_controller.dart';
import '../../data/controller/libraryInfo/create_hall_controller.dart';
import '../../data/seat_locker/seat_locker_controller.dart';
import 'package:library_managment/data/seat_locker/LockerModel.dart';

class LockerListScreen extends StatefulWidget {
  const LockerListScreen({Key? key}) : super(key: key);

  @override
  State<LockerListScreen> createState() => _LockerListScreenState();
}

class _LockerListScreenState extends State<LockerListScreen> {
  final LockerController controller = Get.put(LockerController());

  // 🔥 reuse controllers
  final CreateHallController hallController = Get.put(CreateHallController());
  final SeatLockerController seatLockerController =
  Get.find<SeatLockerController>();

  final box = GetStorage();

  int? selectedHallId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await hallController.fetchHalls();

      // 🔥 AUTO SELECT FIRST HALL
      if (hallController.halls.isNotEmpty) {
        final firstHall = hallController.halls.first;
        setState(() => selectedHallId = firstHall.id);
        await seatLockerController.setHall(firstHall.id!);
      }

      await controller.fetchAssignments();
    });
  }

  void _onHallChanged(int? hallId) async {
    if (hallId == null) return;
    setState(() => selectedHallId = hallId);
    await seatLockerController.setHall(hallId);
  }

  String _formatDate(DateTime? d) {
    if (d == null) return "-";
    return DateFormat('dd MMM yyyy').format(d.toLocal());
  }

  Color _statusColor(String? status) {
    final s = (status ?? "").toLowerCase();
    if (s.contains("active")) return Colors.green.shade600;
    if (s.contains("expired") || s.contains("inactive")) return Colors.grey.shade700;
    if (s.contains("pending")) return Colors.orange.shade700;
    return Colors.blueGrey.shade700;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Locker Assignments",
            style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Obx(() {
        if (hallController.isLoading.value ||
            seatLockerController.isLockersLoading.value ||
            controller.isLoading.value) {
          return const Center(child: LockerListShimmer());
        }

        final halls = hallController.halls;

        List<LockerModel> lockers = List<LockerModel>.from(seatLockerController.lockers);

        lockers.sort((a, b) {
          final aNum = int.tryParse(
              a.lockerNumber.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          final bNum = int.tryParse(
              b.lockerNumber.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          return aNum.compareTo(bNum);
        });

        return RefreshIndicator(
          onRefresh: () async {
            if (selectedHallId != null) {
              await seatLockerController.setHall(selectedHallId!);
            }
            await controller.fetchAssignments();
          },
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              /// ================= HALL DROPDOWN =================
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
              ),

              const SizedBox(height: 16),

              /// ================= LOCKER GRID =================
              const Text(
                "Lockers",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (lockers.isEmpty)
                const Center(child: Text("No lockers found"))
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

                    return Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isBooked ? Colors.red : Colors.green,
                        borderRadius: BorderRadius.circular(8),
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
                                  color: Colors.white, fontSize: 8),
                            ),
                        ],
                      ),
                    );
                  },
                ),

              const SizedBox(height: 24),

            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Icons.add),
        onPressed: () {
          Get.to(() => const LockerAssignScreen());
        },
      ),
    );
  }
}
