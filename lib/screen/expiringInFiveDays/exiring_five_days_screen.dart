import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import '../../data/controller/student/student_controller.dart';

class ExiringFiveDaysScreen extends StatelessWidget {
  const ExiringFiveDaysScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Reports', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0.5,
      ),
      backgroundColor: Colors.white,
      body: Container(
        child: _buildExpiringSoonSubscriptions(),
      ),
    );
  }

  Widget _buildExpiringSoonSubscriptions() {
    final studentController = Get.find<StudentController>();
    final storage = GetStorage();
    final vendorData = storage.read('vendor_id');

    // Support vendor stored as Map, int or string
    final dynamic vendorIdRaw = vendorData is Map ? vendorData['id'] : vendorData;
    final String? vendorId = vendorIdRaw == null ? null : vendorIdRaw.toString();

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

    DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

    return Obx(() {
      if (studentController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (studentController.errorMessage.isNotEmpty || studentController.students.isEmpty) {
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

      // copy students list
      final students = List.from(studentController.students);

      // Filter by vendor if vendorId present
      // final filteredByVendor = (vendorId == null || vendorId.isEmpty)
      //     ? students
      //     : students.where((student) {
      //   final studentVendor = student.vendorId;
      //   final studentVendorStr = studentVendor == null ? '' : studentVendor.toString();
      //   return studentVendorStr == vendorId;
      // }).toList();

      final filteredByVendor = students;

      if (filteredByVendor.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              "No subscriptions found for this vendor.",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        );
      }

      // NOW: filter to only those expiring within next 5 days (including today) and NOT already expired
      final today = _dateOnly(DateTime.now());
      const int windowDays = 5;

      final expiringSoon = filteredByVendor.where((student) {
        final raw = student.expiryDate;
        final parsed = _parseDate(raw);
        if (parsed == null) return false;

        final expiryDateOnly = _dateOnly(parsed.toLocal()); // convert to local then date-only
        final daysUntil = expiryDateOnly.difference(today).inDays;

        // include only if 0 <= daysUntil <= windowDays
        return daysUntil >= 0 && daysUntil <= windowDays;
      }).toList();

      if (expiringSoon.isEmpty) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              "No subscriptions expiring within the next $windowDays days.",
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ),
        );
      }

      // sort by nearest expiry first
      expiringSoon.sort((a, b) {
        final da = _parseDate(a.expiryDate);
        final db = _parseDate(b.expiryDate);
        if (da == null && db == null) return 0;
        if (da == null) return 1;
        if (db == null) return -1;
        return _dateOnly(da.toLocal()).compareTo(_dateOnly(db.toLocal()));
      });

      return SingleChildScrollView(
        child: Card(
          color: const Color(0xFFFFF3E0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with count
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Expiring Soon",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "${expiringSoon.length} found",
                        style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // List of expiring students
                Column(
                  children: expiringSoon.map((student) {
                    final start = _formatDate(student.enrollmentDate);
                    final end = _formatDate(student.expiryDate);

                    final expiryDate = _parseDate(student.expiryDate);
                    final expiryDateOnly = expiryDate != null
                        ? _dateOnly(expiryDate.toLocal())
                        : null;
                    final daysUntil = expiryDateOnly != null ? expiryDateOnly.difference(today).inDays : null;

                    final badge = Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        daysUntil == 0 ? "Expiring today" : "Expiring in $daysUntil day${(daysUntil ?? 0) == 1 ? '' : 's'}",
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );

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
                          // Header Row — Name + Badge
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  "${student.name ?? '-'} • ID: ${student.id ?? '-'} • Seat: ${student.seat ?? '-'}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              badge,
                            ],
                          ),
                          const SizedBox(height: 6),

                          // Dates Row
                          Text(
                            "Start: $start • End: $end",
                            style: TextStyle(
                              fontSize: 13,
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
}
