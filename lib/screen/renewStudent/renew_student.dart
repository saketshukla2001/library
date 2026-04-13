import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:library_managment/utils/colors.dart';

import '../../data/controller/student/student_controller.dart';
import '../../data/model/student/student_model.dart';

class RenewStudent extends StatefulWidget {
  const RenewStudent({super.key});

  @override
  State<RenewStudent> createState() => _RenewStudentState();
}

class _RenewStudentState extends State<RenewStudent> {
  final TextEditingController searchCtrl = TextEditingController();
  String searchText = "";

  static String _formatDate(dynamic date) {
    if (date == null) return "N/A";
    try {
      if (date is String && date.isNotEmpty) {
        return DateFormat('dd MMM yyyy').format(DateTime.parse(date));
      } else if (date is DateTime) {
        return DateFormat('dd MMM yyyy').format(date);
      }
      return "N/A";
    } catch (_) {
      return "N/A";
    }
  }

  static DateTime? _parseDate(dynamic date) {
    try {
      if (date == null) return null;
      if (date is String && date.isNotEmpty) return DateTime.parse(date);
      if (date is DateTime) return date;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _onStudentTap(BuildContext context, StudentModel student) async {
    final currentExpiry = _parseDate(student.expiryDate) ?? DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentExpiry,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    final newExpiryString = DateFormat('yyyy-MM-dd').format(picked);
    final studentController = Get.find<StudentController>();

    await studentController.updateStudentExpiryOnly(
      id: student.id!,
      expiryDate: newExpiryString,
    );
  }

  Widget _buildAvatar(StudentModel student) {
    final placeholder = CircleAvatar(
      radius: 22,
      backgroundColor: Colors.indigo.shade100,
      child: const Icon(Icons.person, color: Colors.indigo),
    );

    final path = student.profileImage;
    if (path == null || path.isEmpty) return placeholder;

    // If full URL
    if (path.startsWith("http")) {
      return CircleAvatar(
        radius: 22,
        backgroundImage: NetworkImage(path),
        onBackgroundImageError: (_, __) {},
        child: Container(),
      );
    }

    // If local file
    final file = File(path);
    if (file.existsSync()) {
      return CircleAvatar(
        radius: 22,
        backgroundImage: FileImage(file),
      );
    }

    return placeholder;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Renew Student', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0.5,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchCtrl,
              decoration: InputDecoration(
                hintText: "Search by name, phone, email...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFFFF3E0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) {
                setState(() {
                  searchText = v.toLowerCase().trim();
                });
              },
            ),
          ),

          // 📋 List
          Expanded(child: _buildUpcomingSubscriptions()),
        ],
      ),
    );
  }

  Widget _buildUpcomingSubscriptions() {
    final studentController = Get.find<StudentController>();

    return Obx(() {
      if (studentController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final students = List<StudentModel>.from(studentController.students);

      // final filteredStudents = searchText.isEmpty
      //     ? students
      //     : students.where((s) {
      //   final name = (s.name ?? "").toLowerCase();
      //   final email = (s.email ?? "").toLowerCase();
      //   final phone = (s.phone ?? "").toLowerCase();
      //   return name.contains(searchText) ||
      //       email.contains(searchText) ||
      //       phone.contains(searchText);
      // }).toList();
      final now = DateTime.now();

      final filteredStudents = students.where((s) {
        final expiryDate = _parseDate(s.expiryDate);

        if (expiryDate == null) return false;

        final expiryOnly =
        DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
        final todayOnly = DateTime(now.year, now.month, now.day);

        final daysUntil = expiryOnly.difference(todayOnly).inDays;

        // ✅ only expired or expiring in 5 days
        final isExpiringOrExpired = daysUntil < 0 || daysUntil <= 5;

        // 🔍 search filter bhi apply hoga
        final name = (s.name ?? "").toLowerCase();
        final email = (s.email ?? "").toLowerCase();
        final phone = (s.phone ?? "").toLowerCase();

        final matchesSearch = searchText.isEmpty ||
            name.contains(searchText) ||
            email.contains(searchText) ||
            phone.contains(searchText);

        return isExpiringOrExpired && matchesSearch;
      }).toList();

      if (filteredStudents.isEmpty) {
        return const Center(child: Text("No data found."));
      }

      // Sort by expiry
      filteredStudents.sort((a, b) {
        final dateA = _parseDate(a.expiryDate);
        final dateB = _parseDate(b.expiryDate);
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        return dateA.compareTo(dateB);
      });

      return ListView.builder(
        itemCount: filteredStudents.length,
        padding: const EdgeInsets.all(12),
        itemBuilder: (context, index) {
          final student = filteredStudents[index];
          final start = _formatDate(student.enrollmentDate);
          final end = _formatDate(student.expiryDate);

          final expiryDate = _parseDate(student.expiryDate);
          final today = DateTime.now();
          int? daysUntil;
          if (expiryDate != null) {
            final expiryOnly = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
            final todayOnly = DateTime(today.year, today.month, today.day);
            daysUntil = expiryOnly.difference(todayOnly).inDays;
          }

          String status = "";
          Color badgeColor = Colors.transparent;

          if (daysUntil != null && daysUntil < 0) {
            status = "Expired";
            badgeColor = Colors.red.shade100;
          } else if (daysUntil != null && daysUntil >= 0 && daysUntil <= 5) {
            status = daysUntil == 0 ? "Expiring today" : "Expiring in +$daysUntil days";
            badgeColor = Colors.orange.shade100;
          }

          final seatName = student.seat?.seatName ?? student.seatId?.toString() ?? "-";

          return InkWell(
            onTap: () => _onStudentTap(context, student),
            child: Card(
              color: AppColors.primaryColor,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    _buildAvatar(student),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name ?? "-",
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text("Hall Name: ${student.hall?.hallName ?? '-'} • Seat: $seatName",
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                          const SizedBox(height: 4),
                          Text("Start: $start • End: $end",
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                        ],
                      ),
                    ),
                    if (status.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          status,
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    });
  }
}
