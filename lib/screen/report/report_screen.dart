import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:library_managment/utils/colors.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

import '../../data/controller/student/student_controller.dart';
import '../../data/model/student/student_model.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  // -------------------- Helpers --------------------
  double _toDouble(String? v) {
    if (v == null || v.isEmpty) return 0.0;
    return double.tryParse(v) ?? 0.0;
  }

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

  // -------------------- PDF --------------------
  Future<void> _generatePdf(BuildContext context, List<StudentModel> students) async {
    try {
      pw.Font baseFont;
      pw.Font boldFont;
      try {
        final fontData = await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
        final boldFontData = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
        baseFont = pw.Font.ttf(fontData.buffer.asByteData());
        boldFont = pw.Font.ttf(boldFontData.buffer.asByteData());
      } catch (_) {
        baseFont = pw.Font.helvetica();
        boldFont = pw.Font.helveticaBold();
      }

      final pdf = pw.Document();
      final dateFormat = DateFormat('dd MMM yyyy');

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) => [
            pw.SizedBox(height: 8),
            pw.Center(
              child: pw.Text(
                'Expiring / Expired Subscriptions Report',
                style: pw.TextStyle(fontSize: 18, font: boldFont),
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              "Generated on ${dateFormat.format(DateTime.now())}",
              style: pw.TextStyle(fontSize: 10, font: baseFont),
            ),
            pw.SizedBox(height: 12),
            pw.Table.fromTextArray(
              border: pw.TableBorder.all(width: 0.5),
              cellAlignment: pw.Alignment.centerLeft,
              headerStyle: pw.TextStyle(fontSize: 10, font: boldFont),
              cellStyle: pw.TextStyle(fontSize: 9, font: baseFont),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
              headers: const ['Name', 'ID', 'Seat', 'Start', 'End', 'Total', 'Pending', 'Status'],
              data: students.map<List<String>>((student) {
                final start = _formatDate(student.enrollmentDate);
                final end = _formatDate(student.expiryDate);
                final expiryDate = _parseDate(student.expiryDate);

                String status = 'N/A';
                if (expiryDate != null) {
                  final today = DateTime.now();
                  final expiryOnly = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
                  final todayOnly = DateTime(today.year, today.month, today.day);
                  final daysUntil = expiryOnly.difference(todayOnly).inDays;
                  if (daysUntil < 0) {
                    status = 'Expired';
                  } else if (daysUntil <= 5) {
                    status = daysUntil == 0 ? 'Expiring today' : 'Expiring in +$daysUntil days';
                  } else {
                    status = 'Active';
                  }
                }

                final seatName = student.seat?.seatName ??
                    student.seatId?.toString() ??
                    '-';
final hallName = student.hall?.hallName.toString();
                final total = _toDouble(student.totalAmount);
                final paid  = _toDouble(student.paidAmount);
                final pending = (total - paid);
                final pendingStr = pending < 0 ? '0.00' : pending.toStringAsFixed(2);

                return [
                  student.name ?? '-',
                  hallName ?? '-',
                  seatName,
                  start,
                  end,
                  total.toStringAsFixed(2),
                  pendingStr,
                  status,
                ];
              }).toList(),
            ),
            pw.SizedBox(height: 16),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                "Total Students: ${students.length}",
                style: pw.TextStyle(fontSize: 10, font: baseFont),
              ),
            ),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      final filename = "subscription_report_${DateTime.now().millisecondsSinceEpoch}.pdf";
      final file = File("${output.path}/$filename");
      await file.writeAsBytes(await pdf.save());

      Get.snackbar("PDF Ready", "Saved to temporary directory");
      await OpenFilex.open(file.path);
    } catch (e) {
      Get.snackbar("Error", "Failed to generate PDF: $e");
    }
  }

  // -------------------- UI --------------------
  @override
  Widget build(BuildContext context) {
    final studentController = Get.find<StudentController>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Reports', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0.5,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
            tooltip: "Download PDF",
            onPressed: () async {
              final students = List<StudentModel>.from(studentController.students);
              if (students.isEmpty) {
                Get.snackbar("No Data", "No student data to export");
                return;
              }
              await _generatePdf(context, students);
            },
          ),
        ],
      ),
      body: _buildUpcomingSubscriptions(),
    );
  }

  Widget _buildUpcomingSubscriptions() {
    final studentController = Get.find<StudentController>();

    return Obx(() {
      if (studentController.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final students = List<StudentModel>.from(studentController.students);
      if (students.isEmpty) {
        return const Center(child: Text("No data found."));
      }

      students.sort((a, b) {
        final dateA = _parseDate(a.expiryDate);
        final dateB = _parseDate(b.expiryDate);
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        return dateA.compareTo(dateB);
      });

      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: students.length,
        itemBuilder: (context, index) {
          final student = students[index];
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
          } else if (daysUntil != null) {
            status = "Active";
            badgeColor = Colors.green.shade100;
          }

          final seatName = student.seat?.seatName ?? student.seatId?.toString() ?? '-';

          final total = _toDouble(student.totalAmount);
          final paid  = _toDouble(student.paidAmount);
          final pending = (total - paid);
          final pendingStr = pending < 0 ? '0.00' : pending.toStringAsFixed(2);

          String _resolveImageUrl(String path) {
            // If already full URL
            if (path.startsWith('http://') || path.startsWith('https://')) {
              return path;
            }

            // Otherwise, build from your API base
            // Example: https://test.nativefriendly.com/storage/...
            // Change base URL if needed
            const baseUrl = "https://test.nativefriendly.com";

            String clean = path.startsWith('/') ? path.substring(1) : path;
            if (!clean.startsWith('storage/')) {
              clean = 'storage/$clean';
            }

            return "$baseUrl/$clean";
          }


          return InkWell(
            onTap: () => _onStudentTap(context, student),
            child: Card(
              color: AppColors.primaryColor,
              elevation: 2,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.indigo.shade100,
                        child: ClipOval(
                          child: (student.profileImage != null && student.profileImage!.isNotEmpty)
                              ? Image.network(
                            _resolveImageUrl(student.profileImage!),
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.person, color: Colors.indigo);
                            },
                          )
                              : const Icon(Icons.person, color: Colors.indigo),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          student.name ?? '-',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (status.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _infoChip(Icons.confirmation_number, "Hall Name: ${student.hall?.hallName ?? '-'}"),
                      const SizedBox(width: 8),
                      _infoChip(Icons.event_seat, "Seat: $seatName"),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _moneyChip("Total", total.toStringAsFixed(2), Colors.green),
                      const SizedBox(width: 8),
                      _moneyChip("Pending", pendingStr, Colors.red),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Start: $start  •  End: $end",
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                ]),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2F7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.black54),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _moneyChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "$label: ₹$value",
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
      ),
    );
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
}
