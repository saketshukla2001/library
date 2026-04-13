import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:library_managment/data/controller/libraryInfo/library_info_controller.dart';
import 'package:library_managment/data/model/plan/plan_model.dart';
import 'package:library_managment/screen/libraryDetails/profile_completion_screen.dart';

import '../../data/controller/plan/plan_controller.dart';

class StudentSubscriptionScreen extends StatefulWidget {
  const StudentSubscriptionScreen({super.key});

  @override
  State<StudentSubscriptionScreen> createState() => _StudentSubscriptionScreenState();
}

class _StudentSubscriptionScreenState extends State<StudentSubscriptionScreen> {
  // Controllers
  final List<TextEditingController> standardPlans = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  final List<String> standardLabels = [
    "Basic Fees + Locker + AC Hall",
    "Basic Fees + Locker",
    "Basic Fees + AC Hall",
  ];

  final List<Map<String, TextEditingController>> customPlans = [
    {"name": TextEditingController(), "amount": TextEditingController()},
  ];

  // Track user choice
  String selectedPlanType = "standard"; // default Standard

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Subscription Plans",
            style: TextStyle(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Step 3 of 4",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                Text("75% completed",
                    style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: 0.75,
              backgroundColor: Colors.redAccent,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 20),

            // ✅ Choice Toggle
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    value: "standard",
                    groupValue: selectedPlanType,
                    onChanged: (value) {
                      setState(() {
                        selectedPlanType = value!;
                      });
                    },
                    title: const Text("Standard Plans"),
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    value: "custom",
                    groupValue: selectedPlanType,
                    onChanged: (value) {
                      setState(() {
                        selectedPlanType = value!;
                      });
                    },
                    title: const Text("Custom Plans"),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ✅ Show Standard or Custom UI
            if (selectedPlanType == "standard") ...[
              const Text("Default Standard Plans",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              _planBox(standardLabels[0], standardPlans[0]),
              const SizedBox(height: 12),
              _planBox(standardLabels[1], standardPlans[1]),
              const SizedBox(height: 12),
              _planBox(standardLabels[2], standardPlans[2]),

              const SizedBox(height: 12),
              // OutlinedButton.icon(
              //   onPressed: () {
              //     setState(() {
              //       standardPlans.add(TextEditingController());
              //     });
              //   },
              //   icon: const Icon(Icons.add, color: Colors.redAccent),
              //   label: const Text("Add Plan",
              //       style: TextStyle(color: Colors.redAccent)),
              //   style: OutlinedButton.styleFrom(
              //     side: const BorderSide(color: Colors.redAccent),
              //     shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(12)),
              //   ),
              // ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.redAccent),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Custom Plans",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // Custom Plan Fields
                    Column(
                      children: List.generate(customPlans.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: customPlans[index]["name"],
                                  decoration: InputDecoration(
                                    labelText: "Field ${index + 1}",
                                    hintText: "Name",
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12)),
                                    filled: true,
                                    fillColor: Colors.grey.shade100,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: customPlans[index]["amount"],
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: "Charges",
                                    hintText: "Amount",
                                    border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12)),
                                    filled: true,
                                    fillColor: Colors.grey.shade100,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.redAccent.shade700),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: () {
                        setState(() {
                          customPlans.add({
                            "name": TextEditingController(),
                            "amount": TextEditingController(),
                          });
                        });
                      },
                      child: const Text("+ Add Field"),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 30),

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
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      List<PlanModel> plans = [];

                      if (selectedPlanType == "standard") {
                        // Collect standard plan data with correct labels
                        for (var i = 0; i < standardPlans.length; i++) {
                          final text = standardPlans[i].text.trim();
                          if (text.isNotEmpty) {
                            plans.add(
                              PlanModel(
                                name: standardLabels[i], // ✅ actual label bhejna
                                price: double.parse(text),
                              ),
                            );
                          }
                        }
                      } else {
                        // Collect custom plan data
                        for (var i = 0; i < customPlans.length; i++) {
                          final name = customPlans[i]["name"]?.text.trim() ?? "";
                          final amount = customPlans[i]["amount"]?.text.trim() ?? "";
                          if (name.isNotEmpty && amount.isNotEmpty) {
                            plans.add(
                              PlanModel(
                                name: name,
                                price: double.parse(amount),
                              ),
                            );
                          }
                        }
                      }

                      if (plans.isNotEmpty) {
                        final controller = PlanController();
                        await controller.savePlans(context, plans);

                        // ✅ Success hone ke baad next screen
                        Get.to(() => const ProfileCompletionScreen());
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Please enter at least one plan")),
                        );
                      }
                    },
                    icon: const Icon(Icons.arrow_forward, color: Colors.white),
                    label: const Text("Save & Continue",
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _planBox(String label, TextEditingController controller) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 14)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "Enter Amount",
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey.shade100,
            ),
          ),
        ],
      ),
    );
  }
}
