import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../../utils/app_constant.dart';


class CreateLockerScreen extends StatefulWidget {
  const CreateLockerScreen({Key? key}) : super(key: key);

  @override
  State<CreateLockerScreen> createState() => _CreateLockerScreenState();
}

class _CreateLockerScreenState extends State<CreateLockerScreen> {
  final _formKey = GlobalKey<FormState>();
  final box = GetStorage();

  int? selectedHallId;
  final TextEditingController codeController = TextEditingController();
  String selectedStatus = "vacant"; // default
  final TextEditingController metaController = TextEditingController();

  bool isSubmitting = false;

  // optional: local halls list (id + name) — if you already have service to fetch halls you can replace this
  List<Map<String, dynamic>> halls = [];

  @override
  void initState() {
    super.initState();
    _fetchHalls(); // fetch halls to show in dropdown
  }

  @override
  void dispose() {
    codeController.dispose();
    metaController.dispose();
    super.dispose();
  }

  Future<void> _fetchHalls() async {
    try {
      final token = box.read("auth_token") ?? "";
      final uri = Uri.parse("${AppConstat.baseUrl}/api/v1/halls");

      final resp = await http.get(uri, headers: {
        "Accept": "application/json",
        if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
      }).timeout(const Duration(seconds: 15));

      if (resp.statusCode == 200) {
        final j = jsonDecode(resp.body);
        List<Map<String, dynamic>> parsed = [];

        Iterable iterate(List raw) sync* {
          for (var item in raw) {
            if (item is Map) yield item;
            else if (item is Map<String, dynamic>) yield item;
          }
        }

        List itemsList = [];
        if (j is Map && j['data'] is List) itemsList = j['data'];
        else if (j is Map && j['halls'] is List) itemsList = j['halls'];
        else if (j is List) itemsList = j;

        for (var item in itemsList) {
          try {
            final m = Map<String, dynamic>.from(item);
            final idRaw = m['id'];
            final id = idRaw is int ? idRaw : (idRaw is String ? int.tryParse(idRaw) : null);
            if (id == null) continue;
            final name = (m['hall_name'] ?? m['name'] ?? "Hall $id").toString();
            parsed.add({"id": id, "name": name});
          } catch (e) {
            // ignore bad item
          }
        }

        // remove duplicates by id (keep first occurrence)
        final seen = <int>{};
        final unique = <Map<String, dynamic>>[];
        for (var p in parsed) {
          final id = p['id'] as int;
          if (!seen.contains(id)) {
            seen.add(id);
            unique.add(p);
          }
        }

        setState(() {
          halls = unique;
          // set selectedHallId only if it exists in new list
          if (halls.isNotEmpty && (selectedHallId == null || !halls.any((h) => h['id'] == selectedHallId))) {
            selectedHallId = halls.first['id'] as int?;
          }
        });
      } else {
        // optionally show an error or leave halls empty
        print("Failed to fetch halls: ${resp.statusCode}");
      }
    } catch (e) {
      print("❌ _fetchHalls error: $e");
    }
  }


  Future<void> _submit() async {

    final vendorId = box.read("vendor_id");
    print("Vendor Id = $vendorId");


    if (!_formKey.currentState!.validate()) return;
    if (selectedHallId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a hall")));
      return;
    }

    setState(() => isSubmitting = true);

    try {
      final token = box.read("auth_token") ?? "";
      final uri = Uri.parse("${AppConstat.baseUrl}/api/v1/hall-lockers"); // <-- adjust endpoint if different

      // meta as array (from comma-separated input)
      final metaRaw = metaController.text.trim();
      final metaList = metaRaw.isEmpty ? [] : metaRaw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

      final body = {
        "vendor_id": vendorId,
        "hall_id": selectedHallId,
        "code": codeController.text.trim(),
        "status": selectedStatus,
        "meta": metaList, // sending list; backend may expect JSON array or string - change if needed
      };

      print("📤 POST $uri");
      print("📦 Body: ${jsonEncode(body)}");

      final resp = await http.post(uri,
          headers: {
            "Content-Type": "application/json",
            "Accept": "application/json",
            if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
          },
          body: jsonEncode(body)).timeout(const Duration(seconds: 20));

      print("📥 ${resp.statusCode} => ${resp.body}");

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        final decoded = jsonDecode(resp.body);
        final success = decoded['success'] == true || resp.statusCode == 201;
        final message = decoded['message'] ?? "Locker created";

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
          Navigator.pop(context, true); // return true so caller can refresh
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to create locker: ${resp.statusCode}")));
      }
    } catch (e) {
      print("❌ create locker error: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inputBorder = OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.grey));
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Create Locker", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Add a new locker", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  // Hall dropdown
                  DropdownButtonFormField<int>(
                    value: selectedHallId,
                    decoration: InputDecoration(
                      labelText: "Select Hall",
                      border: inputBorder,
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                    items: halls.isNotEmpty
                        ? halls.map((h) => DropdownMenuItem<int>(value: h['id'] as int?, child: Text(h['name'] ?? "Hall"))).toList()
                        : [
                      const DropdownMenuItem<int>(value: null, child: Text("Loading halls...")),
                    ],
                    onChanged: (v) => setState(() => selectedHallId = v),
                    validator: (v) => v == null ? "Please select a hall" : null,
                  ),
                  const SizedBox(height: 12),

                  // Locker code
                  TextFormField(
                    controller: codeController,
                    validator: (v) => (v == null || v.trim().isEmpty) ? "Enter locker code" : null,
                    decoration: InputDecoration(labelText: "Locker Code", hintText: "e.g., L01", border: inputBorder, filled: true, fillColor: Colors.grey.shade100),
                  ),
                  const SizedBox(height: 12),

                  // Status dropdown
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(labelText: "Status", border: inputBorder, filled: true, fillColor: Colors.grey.shade100),
                    items: ["vacant", "occupied", "maintenance"]
                        .map((s) => DropdownMenuItem(value: s, child: Text(s[0].toUpperCase() + s.substring(1))))
                        .toList(),
                    onChanged: (v) => setState(() => selectedStatus = v ?? "vacant"),
                  ),
                  const SizedBox(height: 12),

                  // Meta
                  TextFormField(
                    controller: metaController,
                    decoration: InputDecoration(
                      labelText: "Meta (comma-separated)",
                      hintText: "e.g., large,near-door",
                      border: inputBorder,
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFFF3E0),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: isSubmitting ? null : _submit,
                      child: isSubmitting
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text("Create Locker", style: TextStyle(color: Colors.black, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
