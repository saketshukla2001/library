import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/screen/libraryDetails/editLibrary/edit_student_subscription_screen.dart';
import 'package:library_managment/utils/colors.dart';
import '../../../data/controller/libraryInfo/create_hall_controller.dart';
import '../../../data/model/libraryInfo/create_hall_model.dart';

class EditHallScreen extends StatefulWidget {
  const EditHallScreen({super.key});

  @override
  State<EditHallScreen> createState() => _EditHallScreenState();
}

class _EditHallScreenState extends State<EditHallScreen> {
  List<Map<String, dynamic>> halls = [];

  final CreateHallController hallController = Get.put(CreateHallController());

  int maxAllowedHalls = 2;
  Future<void> fetchMaxHallLimit() async {
    try {
      await Future.delayed(
          const Duration(milliseconds: 300)); // small fake delay
      setState(() {
        maxAllowedHalls = 2;
      });

      print("✅ Max allowed halls (manual): $maxAllowedHalls");
    } catch (e) {
      print("❌ Error setting hall limit: $e");
    }
  }

  /// Convert CreateHallModel -> local map (with controllers + flags)
  Map<String, dynamic> _mapFromModel(CreateHallModel m) {
    // parse facilities robustly (handles List, JSON-string, or comma string)
    List<String> parseFacilities(dynamic f) {
      if (f == null) return [];
      if (f is List) return f.map((e) => e.toString()).toList();
      if (f is String) {
        try {
          final decoded = jsonDecode(f);
          if (decoded is List) return decoded.map((e) => e.toString()).toList();
        } catch (_) {}
        final cleaned = f.replaceAll(RegExp(r'[\[\]\"]'), '');
        return cleaned
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
      return [];
    }

    final facList = parseFacilities(m.facilities);

    final locker =
        facList.contains("Locker Facility") || (m.totalLocker ?? 0) > 0;
    final book = facList.contains("Book Facility");
    final acHall = facList.contains("AC Hall");
    final parking = facList.contains("Parking Facility");
    final cafeteria = facList.contains("Cafeteria");
    final water = facList.contains("Drinking Water");

    return {
      "id": m.id, // may be null for newly created items
      "hallNameController": TextEditingController(text: m.hallName ?? ""),
      "totalSeatsController":
          TextEditingController(text: (m.totalSeats ?? 0).toString()),
      "totalLockersController":
          TextEditingController(text: (m.totalLocker ?? 0).toString()),
      "lockerPrefixController":
          TextEditingController(text: m.lockerPrefix ?? "L"),
      "type": m.type ?? "AC",
      "locker": locker,
      "book": book,
      "acHall": acHall,
      "parking": parking,
      "cafeteria": cafeteria,
      "water": water,
    };
  }

  /// Create an empty new hall map
  Map<String, dynamic> _emptyHallMap() {
    return {
      "id": null,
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
    };
  }

  void _addNewHall() {
    if (halls.length >= maxAllowedHalls) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("You can only create up to $maxAllowedHalls hall(s)."),
          backgroundColor: AppColors.primaryColor,
        ),
      );
      return;
    }

    setState(() {
      halls.add(_emptyHallMap());
    });
  }

  Future<void> _loadHalls() async {
    try {
      await hallController.fetchHalls();
      if (hallController.halls.isNotEmpty) {
        // dispose previous controllers first
        for (var h in halls) {
          try {
            (h["hallNameController"] as TextEditingController).dispose();
            (h["totalSeatsController"] as TextEditingController).dispose();
          } catch (_) {}
        }
        setState(() {
          halls = hallController.halls.map((m) => _mapFromModel(m)).toList();
        });
        print("✅ Prefilled ${halls.length} halls from server");
      } else {
        print("⚪ No halls returned from server");
      }
    } catch (e, st) {
      print("❌ _loadHalls error: $e\n$st");
    }
  }

  @override
  void initState() {
    super.initState();

    // Start with one empty row — replaced when server data arrives
    halls.add(_emptyHallMap());
    fetchMaxHallLimit();

    // Fetch after first frame to avoid build/async races
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadHalls());

    // Reactively update UI when controller's halls change later
    ever(hallController.halls, (value) {
      final newList = value as List<CreateHallModel>;
      if (mounted && newList.isNotEmpty) {
        setState(() {
          // dispose previous controllers before replacing to avoid leaks
          for (var h in halls) {
            try {
              (h["hallNameController"] as TextEditingController).dispose();
              (h["totalSeatsController"] as TextEditingController).dispose();
            } catch (_) {}
          }
          halls = newList.map((m) => _mapFromModel(m)).toList();
        });
      }
    });
  }

  @override
  void dispose() {
    // Dispose created TextEditingControllers to avoid leaks
    for (var h in halls) {
      try {
        (h["hallNameController"] as TextEditingController).dispose();
        (h["totalSeatsController"] as TextEditingController).dispose();
      } catch (_) {}
    }
    super.dispose();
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              ...List.generate(halls.length, (index) {
                final hall = halls[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange),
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
                        onChanged: (val) =>
                            setState(() => hall["locker"] = val!),
                        title: const Text("Locker Facility"),
                      ),
                      if (hall["locker"] == true) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: hall["totalLockersController"],
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "Total Lockers",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: hall["lockerPrefixController"],
                          maxLength: 2,
                          decoration: InputDecoration(
                            labelText: "Locker Prefix",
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
                      //   onChanged: (val) => setState(() => hall["book"] = val!),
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


                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () async {
                            final currentIndex = index; // 👈 important fix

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

                            if (confirm == true && mounted) {
                              setState(() {
                                if (currentIndex < halls.length) {
                                  final hall = halls[currentIndex];

                                  // ✅ dispose controllers safely
                                  try {
                                    (hall["hallNameController"] as TextEditingController)
                                        .dispose();
                                    (hall["totalSeatsController"] as TextEditingController)
                                        .dispose();
                                  } catch (_) {}

                                  halls.removeAt(currentIndex); // 👈 safe remove
                                }
                              });
                            }
                          },
                          icon: const Icon(Icons.delete, color: Colors.orange),
                          label: const Text(
                            "Remove",
                            style: TextStyle(color: Colors.orange),
                          ),
                        ),
                      ),
                      /// remove option
                      // Align(
                      //   alignment: Alignment.centerRight,
                      //   child: TextButton.icon(
                      //     onPressed: () {
                      //       setState(() {
                      //         // dispose controllers to avoid memory leak
                      //         try {
                      //           (hall["hallNameController"]
                      //                   as TextEditingController)
                      //               .dispose();
                      //           (hall["totalSeatsController"]
                      //                   as TextEditingController)
                      //               .dispose();
                      //         } catch (_) {}
                      //         halls.removeAt(index);
                      //       });
                      //     },
                      //     icon: const Icon(Icons.delete, color: Colors.orange),
                      //     label: const Text("Remove",
                      //         style: TextStyle(color: Colors.orange)),
                      //   ),
                      // )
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
                      side: const BorderSide(color: Colors.orange),
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _addNewHall,
                    icon: const Icon(Icons.add, color: Colors.redAccent),
                    label: const Text(
                      "Add Hall",
                      style: TextStyle(color: Colors.orange, fontSize: 16),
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
                            backgroundColor: Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: hallController.isLoading.value
                              ? null
                              : () async {
                                  // iterate through local hall maps and call create/update as needed
                                  bool allSuccess = true;
                                  String lastMsg = "";

                                  for (var hall in halls) {
                                    final facilities = <String>[];
                                    if (hall["locker"] == true)
                                      facilities.add("Locker Facility");
                                    if (hall["book"] == true)
                                      facilities.add("Book Facility");
                                    if (hall["acHall"] == true)
                                      facilities.add("AC Hall");
                                    if (hall["parking"] == true)
                                      facilities.add("Parking Facility");
                                    if (hall["cafeteria"] == true)
                                      facilities.add("Cafeteria");
                                    if (hall["water"] == true)
                                      facilities.add("Drinking Water");

                                    final name = (hall["hallNameController"]
                                            as TextEditingController)
                                        .text
                                        .trim();
                                    final seatsText =
                                        (hall["totalSeatsController"]
                                                as TextEditingController)
                                            .text
                                            .trim();
                                    final totalSeats =
                                        int.tryParse(seatsText) ?? 0;
                                    final type =
                                        hall["type"] as String? ?? "AC";

                                    print(
                                        "Sending hall => $name, Facilities => $facilities, id=${hall['id']}");

                                    final bool hasLocker =
                                        hall["locker"] == true;

                                    /// backup
                                    // final int totalLocker =
                                    // hasLocker
                                    //     ? int.tryParse(hall["total_lockers_count"].text.trim()) ?? 0
                                    //     : 0;

                                    final int totalLocker = hasLocker
                                        ? int.tryParse(
                                              (hall["totalLockersController"]
                                                      as TextEditingController)
                                                  .text
                                                  .trim(),
                                            ) ??
                                            0
                                        : 0;

                                    final String? lockerPrefix = hasLocker
                                        ? (hall["lockerPrefixController"]
                                                as TextEditingController)
                                            .text
                                            .trim()
                                        : null;

                                    if ((hall['id'] != null) &&
                                        (hall['id'] is int)) {
                                      // update existing
                                      await hallController.updateHall(
                                        id: hall['id'] as int,
                                        hallName: name,
                                        totalSeats: totalSeats,
                                        type: type,
                                        facilities: facilities,
                                        totalLocker: totalLocker,
                                        lockerPrefix: lockerPrefix.toString(),
                                      );
                                    } else {
                                      // create new
                                      await hallController.createHall(
                                        hallName: name,
                                        totalSeats: totalSeats,
                                        type: type,
                                        facilities: facilities,
                                        totalLocker: totalLocker,
                                        lockerPrefix: lockerPrefix.toString(),
                                      );
                                    }

                                    // check controller.message after each op
                                    final msg = hallController.message.value
                                        .toLowerCase();
                                    lastMsg = hallController.message.value;
                                    if (!(msg.contains("success") ||
                                        msg.contains("created") ||
                                        msg.contains("updated"))) {
                                      allSuccess = false;
                                    }
                                  }

                                  if (allSuccess) {
                                    Get.to(
                                        () => EditStudentSubscriptionScreen());
                                  } else {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(SnackBar(
                                      content: Text(lastMsg.isEmpty
                                          ? "Some operations failed"
                                          : lastMsg),
                                    ));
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
              )
            ],
          ),
        ),
      ),
    );
  }
}
