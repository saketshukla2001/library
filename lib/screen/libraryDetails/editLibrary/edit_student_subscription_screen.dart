import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';
import 'package:library_managment/data/model/plan/plan_model.dart';
import 'package:library_managment/screen/bottomNavBar/bottom_nav_bar.dart';
import 'package:library_managment/screen/libraryDetails/profile_completion_screen.dart';
import '../../../data/controller/plan/plan_controller.dart';
import '../../../data/service/plan/plan_service.dart';
import '../../../utils/app_constant.dart'; // make sure AppConstat.plan is defined here

class EditStudentSubscriptionScreen extends StatefulWidget {
  const EditStudentSubscriptionScreen({super.key});

  @override
  State<EditStudentSubscriptionScreen> createState() => _EditStudentSubscriptionScreenState();
}

class _EditStudentSubscriptionScreenState extends State<EditStudentSubscriptionScreen> {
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

  // Controller / service
  final PlanController _planController = PlanController();
  final PlanService _planService = PlanService();

  // Local raw fetched plans (keeps group id and items)
  final box = GetStorage();
  int? fetchedGroupId;
  List<Map<String, dynamic>> fetchedRawPlans = []; // list of {name, price}

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPlans());
  }

  @override
  void dispose() {
    for (var c in standardPlans) c.dispose();
    for (var m in customPlans) {
      m["name"]?.dispose();
      m["amount"]?.dispose();
    }
    super.dispose();
  }

  Future<void> _loadPlans() async {
    setState(() => isLoading = true);
    try {
      final token = box.read("auth_token") ?? "";
      final uri = Uri.parse(AppConstat.plan);

      print("🔁 Fetching plans from $uri");
      final resp = await http.get(uri, headers: {
        "Accept": "application/json",
        if (token.isNotEmpty) "Authorization": "Bearer $token",
      }).timeout(const Duration(seconds: 20));

      print("📥 HTTP ${resp.statusCode} => ${resp.body}");

      if (resp.statusCode != 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to fetch plans: ${resp.statusCode}")),
        );
        setState(() => isLoading = false);
        return;
      }

      final dynamic data = jsonDecode(resp.body);

      // The actual shape you showed:
      // { success: true, message: "...", data: [ { id: 9, ..., plan: { subscription_plans: [...] } , ... } ] }
      fetchedGroupId = null;
      fetchedRawPlans = [];

      if (data is Map && data['data'] is List && (data['data'] as List).isNotEmpty) {
        final firstGroup = (data['data'] as List).first;
        try {
          final groupMap = Map<String, dynamic>.from(firstGroup);
          // group id (e.g., 9)
          fetchedGroupId = groupMap['id'] is int
              ? groupMap['id'] as int
              : (groupMap['id'] is String ? int.tryParse(groupMap['id']) : null);

          // subscription_plans location: groupMap['plan']['subscription_plans']
          if (groupMap['plan'] != null && groupMap['plan'] is Map && (groupMap['plan']['subscription_plans'] is List)) {
            final rawList = List.from(groupMap['plan']['subscription_plans'] as List);
            for (var item in rawList) {
              try {
                final m = Map<String, dynamic>.from(item);
                final name = (m['name'] ?? "").toString();
                final price = (m['price'] is num) ? (m['price'] as num).toDouble() : double.tryParse((m['price'] ?? "").toString()) ?? 0.0;
                fetchedRawPlans.add({"name": name, "price": price});
              } catch (e) {
                print("⚠️ skip subscription item parse: $e");
              }
            }
          } else {
            print("⚪ group has no plan.subscription_plans");
          }
        } catch (e) {
          print("⚠️ failed to parse firstGroup: $e");
        }
      } else {
        print("⚪ data.data is empty or missing");
      }

      print("🔹 fetchedGroupId: $fetchedGroupId; items: ${fetchedRawPlans.length}");
      for (var p in fetchedRawPlans) {
        print("  - name:${p['name']} price:${p['price']}");
      }

      // Decide prefill strategy: if all fetched names are from standardLabels -> standard, else custom
      final allNames = fetchedRawPlans.map((p) => (p['name'] ?? "").toString().trim()).where((s) => s.isNotEmpty).toList();
      final isAllStandard = allNames.isNotEmpty && allNames.every((n) => standardLabels.contains(n)) && fetchedRawPlans.length <= standardLabels.length;

      if (isAllStandard) {
        // Prefill standard - clear custom
        for (var m in customPlans) {
          m["name"]?.dispose();
          m["amount"]?.dispose();
        }
        customPlans.clear();

        for (var c in standardPlans) c.text = "";

        for (var p in fetchedRawPlans) {
          final name = (p['name'] ?? "").toString();
          final price = (p['price'] ?? 0).toString();
          final idx = standardLabels.indexOf(name);
          if (idx >= 0 && idx < standardPlans.length) {
            standardPlans[idx].text = price;
          }
        }
        setState(() => selectedPlanType = "standard");
        print("✅ Prefilled STANDARD plans");
      } else if (fetchedRawPlans.isNotEmpty) {
        // Prefill custom
        for (var m in customPlans) {
          m["name"]?.dispose();
          m["amount"]?.dispose();
        }
        customPlans.clear();

        for (var p in fetchedRawPlans) {
          customPlans.add({
            "name": TextEditingController(text: (p['name'] ?? "").toString()),
            "amount": TextEditingController(text: (p['price'] ?? 0).toString()),
          });
        }
        setState(() => selectedPlanType = "custom");
        print("✅ Prefilled CUSTOM plans with ${customPlans.length} entries");
      } else {
        print("⚪ No plans returned — leaving default empty UI");
      }
    } catch (e, st) {
      print("❌ _loadPlans error: $e\n$st");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error fetching plans: $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _onSavePressed() async {
    // Build PlanModel list from UI
    final List<PlanModel> plansToSend = [];

    if (selectedPlanType == "standard") {
      for (var i = 0; i < standardPlans.length; i++) {
        final text = standardPlans[i].text.trim();
        if (text.isNotEmpty) {
          final price = double.tryParse(text) ?? 0;
          plansToSend.add(PlanModel(name: standardLabels[i], price: price));
        }
      }
    } else {
      for (var i = 0; i < customPlans.length; i++) {
        final name = customPlans[i]["name"]?.text.trim() ?? "";
        final amt = customPlans[i]["amount"]?.text.trim() ?? "";
        if (name.isNotEmpty && amt.isNotEmpty) {
          final price = double.tryParse(amt) ?? 0;
          plansToSend.add(PlanModel(name: name, price: price));
        }
      }
    }

    if (plansToSend.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter at least one plan")));
      return;
    }

    try {
      if (fetchedGroupId != null) {
        final planRequest = PlanRequest(subscriptionPlans: plansToSend);
        final updated = await _planService.updatePlan(fetchedGroupId!, planRequest);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(updated.message)));
        // navigate on success if success flag true
        if (updated.success) {
          Get.to(() => BottomNavBar(initialIndex: 2,));
        }
      } else {
        // No group id: create all at once using controller
        await _planController.savePlans(context, plansToSend);
        Get.offAll(() => const BottomNavBar(initialIndex: 2));
      }
    } catch (e) {
      print("❌ Error saving/updating plans: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Widget _loadingOverlay() {
    if (!isLoading) return const SizedBox.shrink();
    return Container(
      color: Colors.black.withOpacity(0.04),
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFFFFAF5),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Text("Subscription Plans", style: TextStyle(color: Colors.black)),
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
                    const Text("Step 3 of 4", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    Text("75% completed", style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: 0.75, backgroundColor: Colors.orange, color: Colors.orange),
                const SizedBox(height: 20),

                // Choice Toggle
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

                // Show Standard or Custom UI
                if (selectedPlanType == "standard") ...[
                  const Text("Default Standard Plans", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _planBox(standardLabels[0], standardPlans[0]),
                  const SizedBox(height: 12),
                  _planBox(standardLabels[1], standardPlans[1]),
                  const SizedBox(height: 12),
                  _planBox(standardLabels[2], standardPlans[2]),
                  const SizedBox(height: 12),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.orange),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Custom Plans", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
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
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                        filled: true,
                                        fillColor: Colors.grey.shade100,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (customPlans.length > 1)
                                    IconButton(
                                      onPressed: () {
                                        setState(() {
                                          customPlans[index]["name"]?.dispose();
                                          customPlans[index]["amount"]?.dispose();
                                          customPlans.removeAt(index);
                                        });
                                      },
                                      icon: const Icon(Icons.delete, color: Colors.orange),
                                    ),
                                ],
                              ),
                            );
                          }),
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.orange),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: isLoading ? null : _onSavePressed,
                        icon: isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.arrow_forward, color: Colors.white),
                        label: const Text("Save & Continue", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
        _loadingOverlay(),
      ],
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
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: "Enter Amount",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
              fillColor: Colors.grey.shade100,
            ),
          ),
        ],
      ),
    );
  }
}
