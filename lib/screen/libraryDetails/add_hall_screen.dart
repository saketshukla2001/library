import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/screen/libraryDetails/student_subscription_screen.dart';
import 'package:library_managment/utils/colors.dart';
import '../../data/controller/libraryInfo/create_hall_controller.dart';


class HallSetupScreen extends StatefulWidget {
  const HallSetupScreen({super.key});

  @override
  State<HallSetupScreen> createState() => _HallSetupScreenState();
}

class _HallSetupScreenState extends State<HallSetupScreen> {
  List<Map<String, dynamic>> halls = [];

  final CreateHallController hallController = Get.put(CreateHallController());

  int maxAllowedHalls = 2;
  Future<void> fetchMaxHallLimit() async {
    try {
      // 🧩 Manually define the allowed hall limit
      await Future.delayed(const Duration(milliseconds: 300)); // small fake delay
      setState(() {
        maxAllowedHalls = 2; // 👉 change this number as needed
      });

      print("✅ Max allowed halls (manual): $maxAllowedHalls");
    } catch (e) {
      print("❌ Error setting hall limit: $e");
    }
  }



  void _addNewHall() {
    if (halls.length >= maxAllowedHalls) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text("You can only create up to $maxAllowedHalls hall(s)."),
          backgroundColor: AppColors.primaryColor,
        ),
      );
      return;
    }

    setState(() {
      halls.add({
        "hallNameController": TextEditingController(),
        "totalSeatsController": TextEditingController(),
        "totalLockersController": TextEditingController(),
        "lockerPrefixController": TextEditingController(text: "L"),
        "type": "AC",
        "locker": false,
        "book": false,
        "acHall": false,
        "parking": false,
        "cafeteria": false,
        "water": false,
      });
    });
  }


  @override
  void initState() {
    super.initState();
    _addNewHall();
    fetchMaxHallLimit();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Hall Setup", style: TextStyle(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [



            SizedBox(height: 10,),

            ...List.generate(halls.length, (index) {
              final hall = halls[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Hall ${index + 1}",
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),

                    /// Hall Name
                    TextFormField(
                      controller: hall["hallNameController"],
                      decoration: InputDecoration(
                        labelText: "Hall Name",
                        hintText: "e.g., Hall A",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                    ),
                    const SizedBox(height: 16),

                    /// Total Seats
                    TextFormField(
                      controller: hall["totalSeatsController"],
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Total Seats",
                        hintText: "e.g., 60",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                    ),
                    const SizedBox(height: 16),

                    /// Hall Type
                    DropdownButtonFormField<String>(
                      value: hall["type"],
                      decoration: InputDecoration(
                        labelText: "Type",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                      items: ["AC", "Non-AC"]
                          .map((s) =>
                          DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (val) {
                        setState(() => hall["type"] = val);
                      },
                    ),

                    const SizedBox(height: 20),
                    const Text("Facilities",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),

                    CheckboxListTile(
                      value: hall["locker"],
                      onChanged: (val) => setState(() => hall["locker"] = val!),
                      title: const Text("Locker Facility"),
                    ),

                    /// 🔥 SHOW ONLY IF LOCKER ENABLED
                    if (hall["locker"] == true) ...[
                      const SizedBox(height: 12),

                      /// Total Lockers (same like seats)
                      TextFormField(
                        controller: hall["totalLockersController"],
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Total Lockers",
                          hintText: "e.g., 30",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// Locker Prefix
                      TextFormField(
                        controller: hall["lockerPrefixController"],
                        maxLength: 2,
                        decoration: InputDecoration(
                          labelText: "Locker Prefix",
                          hintText: "e.g., L",
                          counterText: "",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                        ),
                      ),
                    ],
                    // CheckboxListTile(
                    //   value: hall["book"],
                    //   onChanged: (val) =>
                    //       setState(() => hall["book"] = val!),
                    //   title: const Text("Book Facility"),
                    // ),
                    // CheckboxListTile(
                    //   value: hall["acHall"],
                    //   onChanged: (val) =>
                    //       setState(() => hall["acHall"] = val!),
                    //   title: const Text("AC Hall"),
                    // ),
                    // CheckboxListTile(
                    //   value: hall["parking"],
                    //   onChanged: (val) =>
                    //       setState(() => hall["parking"] = val!),
                    //   title: const Text("Parking Facility"),
                    // ),
                    // CheckboxListTile(
                    //   value: hall["cafeteria"],
                    //   onChanged: (val) =>
                    //       setState(() => hall["cafeteria"] = val!),
                    //   title: const Text("Cafeteria"),
                    // ),
                    // CheckboxListTile(
                    //   value: hall["water"],
                    //   onChanged: (val) =>
                    //       setState(() => hall["water"] = val!),
                    //   title: const Text("Drinking Water"),
                    // ),

                    /// remove option
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () async {
                          final currentIndex = index; // 👈 FIX

                          final confirm = await showDialog<bool>(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => AlertDialog(
                              title: const Text("Confirm Delete"),
                              content: const Text(
                                "Are you sure you want to delete this hall permanently?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text("Cancel"),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: const Text(
                                    "Delete",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            setState(() {
                              if (currentIndex < halls.length) {
                                halls.removeAt(currentIndex); // 👈 safe remove
                              }
                            });
                          }
                        },
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        label: const Text(
                          "Remove",
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    )
                  ],
                ),
              );
            }),

            Align(
              alignment: Alignment.center,
              child: SizedBox(
                width: double.infinity, // 👈 full width
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _addNewHall,
                  icon: const Icon(Icons.add, color: Colors.redAccent),
                  label: const Text(
                    "Add Hall",
                    style: TextStyle(color: Colors.redAccent, fontSize: 16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.arrow_back),
                    label: const Text("Back"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: hallController.isLoading.value
                        ? null
                        : () async {
                      try {
                        hallController.isLoading.value = true;

                        bool allSuccess = true;

                        for (var hall in halls) {
                          final List<String> facilities = [];

                          if (hall["locker"] == true) facilities.add("Locker Facility");
                          if (hall["book"] == true) facilities.add("Book Facility");
                          if (hall["acHall"] == true) facilities.add("AC Hall");
                          if (hall["parking"] == true) facilities.add("Parking Facility");
                          if (hall["cafeteria"] == true) facilities.add("Cafeteria");
                          if (hall["water"] == true) facilities.add("Drinking Water");

                          final hallName = hall["hallNameController"].text.trim();
                          final totalSeats = int.tryParse(
                            hall["totalSeatsController"].text.trim(),
                          ) ??
                              0;

                          if (hallName.isEmpty || totalSeats <= 0) {
                            allSuccess = false;
                            continue;
                          }
                          final bool hasLocker = hall["locker"] == true;

                          final int totalLocker =
                          hasLocker
                              ? int.tryParse(hall["totalLockersController"].text.trim()) ?? 0
                              : 0;

                          final String? lockerPrefix = hasLocker
                              ? hall["lockerPrefixController"].text.trim()
                              : null;

                          print(
                            "🚀 Sending Hall => $hallName | Seats => $totalSeats | Facilities => $facilities",
                          );

                          final success = await hallController.createHall(
                            hallName: hallName,
                            totalSeats: totalSeats,
                            type: hall["type"],
                            facilities: facilities,
                            totalLocker: totalLocker,
                            lockerPrefix: lockerPrefix.toString(),
                          );

                          if (!success) {
                            allSuccess = false;
                            break;
                          }
                        }

                        if (allSuccess) {
                          Get.off(() => const StudentSubscriptionScreen());

                          Get.snackbar(
                            "Success",
                            "All halls created successfully",
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        } else {
                          Get.snackbar(
                            "Error",
                            hallController.message.value.isNotEmpty
                                ? hallController.message.value
                                : "Something went wrong while creating halls",
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        }
                      } catch (e) {
                        Get.snackbar(
                          "Error",
                          e.toString(),
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      } finally {
                        hallController.isLoading.value = false;
                      }
                    },



                    icon: hallController.isLoading.value
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                        : const Icon(Icons.arrow_forward,
                        color: Colors.white),
                    label: Text(
                      hallController.isLoading.value
                          ? "Saving..."
                          : "Save & Continue",
                      style: const TextStyle(color: Colors.white),
                    ),
                  )),
                ),
              ],
            ),
            SizedBox(height: 40,)
          ],
        ),
      ),
    );
  }
}
