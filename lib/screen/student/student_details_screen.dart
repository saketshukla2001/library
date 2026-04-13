import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';
import 'package:library_managment/screen/student/studentEditScreen/student_edit_screen.dart';
import 'package:library_managment/utils/app_constant.dart';
import 'package:library_managment/utils/colors.dart';
import '../../data/model/student/student_model.dart';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class StudentDetailScreen extends StatelessWidget {
  final StudentModel student;

  const StudentDetailScreen({super.key, required this.student});

  String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "--";
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return "--";
    }
  }

  Future<void> generateStudentIdCard(BuildContext context) async {
    final pdf = pw.Document();

    final imageUrl =
        (student.profileImage != null && student.profileImage!.isNotEmpty)
            ? "${AppConstat.baseUrl}/storage/${student.profileImage}"
            : "https://via.placeholder.com/150";

    // 🖼️ Download image from URL
    final image = await networkImage(imageUrl);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey600, width: 2),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text("STUDENT ID CARD",
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.deepOrange,
                    )),
                pw.SizedBox(height: 12),
                pw.Container(
                  width: 100,
                  height: 100,
                  decoration: pw.BoxDecoration(
                    shape: pw.BoxShape.circle,
                    image:
                        pw.DecorationImage(image: image, fit: pw.BoxFit.cover),
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  student.name ?? "Unknown",
                  style: pw.TextStyle(
                      fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 4),
                pw.Text("Phone: ${student.phone ?? 'N/A'}",
                    style: const pw.TextStyle(fontSize: 12)),
                pw.Text("Email: ${student.email ?? 'N/A'}",
                    style: const pw.TextStyle(fontSize: 12)),
                pw.SizedBox(height: 10),
                pw.Divider(thickness: 1, color: PdfColors.grey),
                pw.SizedBox(height: 8),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("Hall ID:",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(student.hall?.hallName ?? "N/A"),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("Seat No.:",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(student.seat?.seatName ?? "N/A"),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("Subscription:",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text(student.subscriptionName ?? "N/A"),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Divider(thickness: 1, color: PdfColors.grey),
                pw.SizedBox(height: 6),
                pw.Text(
                  "Issued: ${formatDate(student.enrollmentDate)}",
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  "Valid Till: ${formatDate(student.expiryDate)}",
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  "Library Name: ${student.vendorId ?? 'ABC Library'}",
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blueGrey700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    // 🧾 Show PDF preview & allow download/print
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: "${student.name ?? 'student'}_id_card.pdf",
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        (student.profileImage != null && student.profileImage!.isNotEmpty)
            ? "${AppConstat.baseUrl}/storage/${student.profileImage}"
            : "https://via.placeholder.com/150";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Student Details",
            style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 🧑‍🎓 Profile Image
              CircleAvatar(
                radius: 60,
                backgroundImage: NetworkImage(imageUrl),
                backgroundColor: Colors.grey.shade200,
              ),
              const SizedBox(height: 12),
              Text(
                student.name ?? "Unknown",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "📞 ${student.phone ?? "No Phone"}",
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const Divider(height: 30, thickness: 1),

              // 🏫 Basic Details Card
              _buildInfoCard(
                title: "Basic Info",
                items: [
                  {"Email": student.email ?? "N/A"},
                  {"Gender": student.gender ?? "N/A"},
                  {"Address": student.address ?? "N/A"},
                  //{"Date of Birth": student.dob ?? "--"},
                  {"Enrollment Date": formatDate(student.enrollmentDate)},
                  {"Expiry Date": formatDate(student.expiryDate)},
                ],
              ),

              const SizedBox(height: 12),

              _buildInfoCard(
                title: "Payment Details",
                items: [
                  {"Total Amount": "₹${student.totalAmount ?? "0"}"},
                  {"Paid Amount": "₹${student.paidAmount ?? "0"}"},
                  {"Status": student.paymentStatus ?? "Pending"},
                ],
              ),

              const SizedBox(height: 12),

              // 📚 Subscription Info Card
              _buildInfoCard(
                title: "Subscription Info",
                items: [
                  {"Subscription": student.subscriptionName ?? "N/A"},
                  {"Hall ID": student.hall?.hallName ?? "N/A"},
                  {"Seat No.": student.seat?.seatName ?? "N/A"},
                  {"Vendor ID": student.vendorId.toString() ?? "N/A"},
                ],
              ),

              const SizedBox(height: 20),

              if (student.idImage != null && student.idImage!.isNotEmpty) ...[
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Student ID Card",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    "${AppConstat.baseUrl}/storage/${student.idImage}",
                    fit: BoxFit.cover,
                    height: 200,
                    width: double.infinity,
                  ),
                ),
                const SizedBox(height: 20),
              ],

              Row(children: [
                ElevatedButton.icon(
                  onPressed: () => generateStudentIdCard(context),
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text("Download ID Card"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ]),
              SizedBox(
                height: 20,
              ),

              SizedBox(
                width: 20,
              ),
              Container(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.to(() =>
                        StudentEditScreen(studentId: student.id.toString()));
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text(
                    "Edit Student Info",
                    style: TextStyle(fontSize: 14),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      {required String title, required List<Map<String, String>> items}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: AppColors.primaryColor,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.black87)),
            const SizedBox(height: 10),
            ...items.map((item) {
              final key = item.keys.first;
              final value = item.values.first;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "$key: ",
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                          fontSize: 12),
                    ),
                    Expanded(
                      child: Text(
                        value,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
