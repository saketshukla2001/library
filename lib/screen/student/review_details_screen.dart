import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:library_managment/data/controller/libraryInfo/library_info_controller.dart';
import 'package:library_managment/screen/bottomNavBar/bottom_nav_bar.dart';
import 'package:library_managment/utils/app_constant.dart';
import 'package:library_managment/utils/colors.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../data/controller/student/student_controller.dart';
import '../../data/model/auth/login_model.dart';

class ReviewDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> reviewData;
  const ReviewDetailsScreen({super.key, required this.reviewData});

  @override
  State<ReviewDetailsScreen> createState() => _ReviewDetailsScreenState();

  /// Helper widget for key-value rows
  static Widget _detailRow(String key, String value,
      {bool isBold = false, bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
              child: Text(key,
                  style: const TextStyle(fontSize: 12, color: Colors.grey))),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
              color: highlight ? Colors.black : Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewDetailsScreenState extends State<ReviewDetailsScreen> {
  final LibraryInfoController libraryController =
      Get.put(LibraryInfoController());
  final StudentController studentController = Get.put(StudentController());
  final TextEditingController paidAmountController = TextEditingController();
  final TextEditingController pendingAmountController = TextEditingController();

  final box = GetStorage();

  late Map<String, dynamic> student;
  late String hallName;
  late String seat;
  late String planName;
  late dynamic planPrice;
  late String startDate;
  late String expiryDate;
  late int hallId;
  late int seatId;
  late String? lockerId;
  late File profileImage;
  String selectedStatus = "Pending";
  dynamic vendorId;
  bool isSubmitting = false;


  @override
  void initState() {
    super.initState();

    // Extracting data safely
    student = widget.reviewData["student"] ?? {};

    hallName  = widget.reviewData["hallName"]?.toString() ?? "N/A";
    seat      = widget.reviewData["seat"]?.toString() ?? "N/A";
    planName  = widget.reviewData["planName"]?.toString() ?? "N/A";
    planPrice = widget.reviewData["planPrice"] ?? 0;

    startDate  = widget.reviewData["enrollment_date"]?.toString() ?? "N/A";
    expiryDate = widget.reviewData["expiry_date"]?.toString() ?? "N/A";

    hallId = int.tryParse(widget.reviewData["hall_id"]?.toString() ?? "0") ?? 0;
    seatId = int.tryParse(widget.reviewData["seat_id"]?.toString() ?? "0") ?? 0;

    lockerId = widget.reviewData["locker_id"]?.toString();

    vendorId = box.read("vendor_id");

    print("vendor id raw: $vendorId");

    // Extract id safely from Map OR Model
    if (vendorId is Map && vendorId.containsKey('id')) {
      vendorId = vendorId['id'];
    } else if (vendorId is LoginModel) {
      vendorId = vendorId.id;
    } else if (vendorId is String) {
      vendorId = int.tryParse(vendorId) ?? vendorId;
    }

    print("📦 Review Screen Data: ${widget.reviewData}");

    libraryController.fetchLibraries();
  }

  File? toFile(dynamic path) {
    if (path == null) return null;
    final file = File(path.toString());
    return file.existsSync() ? file : null;
  }

  String formatDate(String dateString) {
    try {
      // If dateString = "28/11/2025"
      final parts = dateString.split('/');
      final formatted = "${parts[2]}-${parts[1]}-${parts[0]}";
      return formatted;
    } catch (e) {
      print("⚠️ Date formatting failed for: $dateString");
      return dateString;
    }
  }

  void _submit() async {
    // 🟢 Step 1: Basic Validation
    List<String> missingFields = [];

    if (student['name'] == null || student['name'].toString().trim().isEmpty) {
      missingFields.add("Name");
    }
    if (student['email'] == null ||
        student['email'].toString().trim().isEmpty) {
      missingFields.add("Email");
    }
    if (student['phone'] == null ||
        student['phone'].toString().trim().isEmpty) {
      missingFields.add("Phone Number");
    }
    if (student['address'] == null ||
        student['address'].toString().trim().isEmpty) {
      missingFields.add("Address");
    }
    if (planName == null || planName.toString().trim().isEmpty) {
      missingFields.add("Plan Name");
    }
    if (planPrice == null || planPrice.toString().trim().isEmpty) {
      missingFields.add("Plan Price");
    }
    if (hallId == null || hallId.toString().trim().isEmpty) {
      missingFields.add("Hall ID");
    }
    if (seat == null || seat.toString().trim().isEmpty) {
      missingFields.add("Seat");
    }
    if (paidAmountController.text.trim().isEmpty) {
      missingFields.add("Paid Amount");
    }

// ✅ Show all missing fields if any
    if (missingFields.isNotEmpty) {
      Get.snackbar(
        "Missing Fields ⚠️",
        "Please fill the following fields: ${missingFields.join(', ')}",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: const Color(0xFFFFFFFF),
      );
      return;
    }

    await studentController.createStudent(
      name: student['name']?.toString() ?? "",
      vendorId: vendorId?.toString() ?? "0",
      email: student['email']?.toString() ?? "",
      phone: student['phone']?.toString() ?? "",
      address: student['address']?.toString() ?? "",
      gender: student['gender']?.toString() ?? "Male",
      enrollmentDate: formatDate(startDate),
      expiryDate: formatDate(expiryDate),
      totalAmount: planPrice?.toString() ?? "0",
      paidAmount: selectedStatus == "pending"
          ? pendingAmountController.text.trim()
          : paidAmountController.text.trim(),
      paymentStatus: selectedStatus,
      hallId: hallId.toString(),
      seatId: seatId.toString(),
      lockerId: lockerId,
      idName: student['idProof']?.toString() ?? "",
      subscriptionName: planName?.toString() ?? "None",
      profileImage: toFile(student['studentPhoto']),
      idImage: toFile(student['idImage']),
    );

    print("📦 --- Student Data Sending ---");
    print("🧍‍♂️ Name: ${student['name']}");
    print("vendor id: $vendorId");
    print("📧 Email: ${student['email']}");
    print("📞 Phone: ${student['phone']}");
    print("🏠 Address: ${student['address']}");
    print("⚧ Gender: ${student['gender']}");
    print("📅 Enrollment Date: $startDate");
    print("📆 Expiry Date: $expiryDate");
    print("💰 Total Amount: ${planPrice?.toString()}");
    print("💸 Paid Amount: ${paidAmountController.text.trim()}");
    print("💸 Pending Amount: ${pendingAmountController.text.trim()}");
    print("💳 Payment Status: ${selectedStatus ?? "Pending"}");
    print("🏢 Hall ID: ${hallId?.toString()}");
    print("💺 Seat: ${seat.toString()}");
    print("🪪 ID Proof: ${student['idProof']}");
    print("📘 Subscription Name: ${planName ?? "None"}");
    print("🖼️ Profile Image Path: ${student['studentPhoto']}");
    print("📎 ID Image Path: ${student['idImage']}");
    print(
        "📂 Profile Image File Exists: ${toFile(student['studentPhoto'])?.existsSync()}");
    print(
        "📂 ID Image File Exists: ${toFile(student['idImage'])?.existsSync()}");
    print("---------------------------------------");
    // 🟢 Step 3: Handle Response
    if (studentController.message.value.isNotEmpty) {
      print("✅ Student Added: ${studentController.student.value?.name}");
      Get.snackbar(
        "Success 🎉",
        studentController.message.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      //Get.to(() => BottomNavBar());
      Get.offAll(() => BottomNavBar());
    } else if (studentController.error.value.isNotEmpty) {
      print("❌ Error aa rhia hai: ${studentController.error.value}");
      Get.snackbar(
        "Error ❌ ",
        studentController.error.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.primaryColor,
        colorText: Colors.black,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    print("vendor id: $vendorId");
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        elevation: 0,
        title: const Text(
          "Review Details",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              /// 🧑 Student Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Header Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // CircleAvatar(
                        //  radius: 24,
                        //  backgroundImage: Image.asset(
                        //    c
                        //  ),
                        // ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student["name"] ?? "Unknown Student",
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                "Email: ${student["email"] ?? "N/A"}",
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text("New Registration",
                              style: TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    /// Dynamic Details
                    ReviewDetailsScreen._detailRow("Study Hall", hallName),
                    ReviewDetailsScreen._detailRow("Seat Number", seat),
                    ReviewDetailsScreen._detailRow("Start Date", startDate),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// 💰 Plan Details
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Header
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 18),
                        const SizedBox(width: 8),
                        Text(planName,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text("Selected",
                              style: TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    ReviewDetailsScreen._detailRow("Plan Name", planName),
                    ReviewDetailsScreen._detailRow(
                        "Plan Price", "₹ ${planPrice.toString()}"),
                    ReviewDetailsScreen._detailRow(
                        "Duration", "As per plan details"),
                    ReviewDetailsScreen._detailRow("Discount", "None"),

                    const Divider(height: 24),

                    ReviewDetailsScreen._detailRow(
                        "Total Due Today", "₹ ${planPrice.toString()}",
                        isBold: true, highlight: true),

                    const SizedBox(height: 8),
                    const Text(
                      "Recurring monthly from the selected start date. Deposit is refundable upon seat release.",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Obx(() {
                if (libraryController.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                if (libraryController.errorMessage.isNotEmpty) {
                  return const Center(
                    child: Text('No Data Found'),
                  );
                }

                final library = libraryController.libraries.isNotEmpty
                    ? libraryController.libraries.first
                    : libraryController.library.value;

                return Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.center, // 👈 center align karega
                  children: [
                    if (library?.qr1 != null)
                      Column(
                        children: [
                          Image.network(
                            "${AppConstat.baseUrl}${library!.qr1!}",
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "QR Code 1",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    if (library?.qr2 != null) ...[
                      const SizedBox(height: 16),
                      Column(
                        children: [
                          Image.network(
                            "${AppConstat.baseUrl}${library!.qr2!}",
                            height: 250,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "QR Code 2",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ],
                );
              }),


              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: InputDecoration(
                  labelText: "Payment Status",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                ),
                dropdownColor: Colors.white,
                items: const [
                  DropdownMenuItem(
                    value: "Pending",
                    child: Row(
                      children: [
                        Icon(Icons.hourglass_bottom, color: Colors.orange, size: 18),
                        SizedBox(width: 8),
                        Text("Pending"),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: "Paid",
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 18),
                        SizedBox(width: 8),
                        Text("Fully Paid"),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedStatus = value!;
                  });
                  print("Selected Payment Status: $selectedStatus");
                },
              ),

              const SizedBox(height: 20),

              TextField(
                controller: paidAmountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Paid Amount",
                  hintText: "Enter paid amount",
                  prefixIcon: const Icon(Icons.currency_rupee),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              if (selectedStatus == "Pending") ...[
                TextField(
                  controller: pendingAmountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Pending Amount",
                    hintText: "Enter pending amount",
                    prefixIcon: const Icon(Icons.currency_rupee),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              SizedBox(
                height: 16,
              ),

              /// 🧾 Action Buttons
              Row(
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.edit, size: 14),
                    label: const Text("Edit Selection", style: TextStyle(fontSize: 12),),
                    onPressed: () {
                      Navigator.pop(context); // 👈 back to seat selection
                    },
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                      icon: const Icon(Icons.download_outlined, size: 14),
                      label: const Text("Download Summary", style: TextStyle(fontSize: 12),),
                      onPressed: () async {
                        final pdf = pw.Document();

                        // Accessing your data dynamically (assuming you're in ReviewDetailsScreen)
                        final data = widget.reviewData;

                        // 🧾 Create the PDF page
                        pdf.addPage(
                          pw.Page(
                            pageFormat: PdfPageFormat.a4,
                            margin: const pw.EdgeInsets.all(24),
                            build: (pw.Context context) {
                              return pw.Column(
                                crossAxisAlignment: pw.CrossAxisAlignment.start,
                                children: [
                                  pw.Center(
                                    child: pw.Text(
                                      "📚 Library Registration Summary",
                                      style: pw.TextStyle(
                                        fontSize: 22,
                                        fontWeight: pw.FontWeight.bold,
                                        color: PdfColors.redAccent,
                                      ),
                                    ),
                                  ),
                                  pw.SizedBox(height: 16),
                                  pw.Divider(),

                                  // Student Details
                                  pw.Text("👤 Student Information",
                                      style: pw.TextStyle(
                                          fontSize: 16,
                                          fontWeight: pw.FontWeight.bold)),
                                  pw.SizedBox(height: 8),
                                  pw.Text(
                                      "Name: ${data["student"]["name"] ?? "N/A"}"),
                                  pw.Text(
                                      "Email: ${data["student"]["email"] ?? "N/A"}"),
                                  pw.Text(
                                      "Phone: ${data["student"]["phone"] ?? "N/A"}"),
                                  pw.SizedBox(height: 16),

                                  // Seat & Hall Details
                                  pw.Text("🏫 Hall & Seat Details",
                                      style: pw.TextStyle(
                                          fontSize: 16,
                                          fontWeight: pw.FontWeight.bold)),
                                  pw.SizedBox(height: 8),
                                  pw.Text("Hall: ${data["hallName"] ?? "N/A"}"),
                                  pw.Text("Seat: ${data["seat"] ?? "N/A"}"),
                                  pw.Text(
                                      "Start Date: ${data["startDate"] ?? "N/A"}"),
                                  pw.SizedBox(height: 16),

                                  // Plan Details
                                  pw.Text("💳 Plan Information",
                                      style: pw.TextStyle(
                                          fontSize: 16,
                                          fontWeight: pw.FontWeight.bold)),
                                  pw.SizedBox(height: 8),
                                  pw.Text(
                                      "Plan Name: ${data["planName"] ?? "N/A"}"),
                                  pw.Text(
                                      "Price: ₹${data["planPrice"] ?? "0"}"),
                                  pw.SizedBox(height: 16),

                                  pw.Divider(),
                                  pw.SizedBox(height: 8),

                                  // Total Due
                                  pw.Row(
                                    mainAxisAlignment:
                                        pw.MainAxisAlignment.spaceBetween,
                                    children: [
                                      pw.Text("Total Due Today:",
                                          style: pw.TextStyle(
                                              fontSize: 16,
                                              fontWeight: pw.FontWeight.bold)),
                                      pw.Text("₹${data["planPrice"] ?? "0"}",
                                          style: pw.TextStyle(
                                              fontSize: 16,
                                              fontWeight: pw.FontWeight.bold,
                                              color: PdfColors.red)),
                                    ],
                                  ),
                                  pw.SizedBox(height: 20),

                                  pw.Center(
                                    child: pw.Text(
                                      "Thank you for registering!",
                                      style: pw.TextStyle(
                                        fontSize: 14,
                                        fontStyle: pw.FontStyle.italic,
                                        color: PdfColors.grey700,
                                      ),
                                    ),
                                  ),
                                  pw.Center(
                                    child: pw.Text(
                                      "Visit again 💫",
                                      style: pw.TextStyle(
                                          fontSize: 12,
                                          color: PdfColors.grey600),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        );

                        // 🗂 Save PDF file locally
                        final output = await getTemporaryDirectory();
                        final file = File("${output.path}/Library_Summary.pdf");
                        await file.writeAsBytes(await pdf.save());

                        // 📂 Open or share PDF
                        await Printing.sharePdf(
                            bytes: await pdf.save(),
                            filename: "Library_Summary.pdf");

                        // ✅ Confirmation snackbar
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("PDF downloaded successfully!"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }),
                ],
              ),

              const SizedBox(height: 20),

              /// ✅ Final Submit
              ElevatedButton(
                onPressed: isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: isSubmitting
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
                    : const Text(
                  "Submit",
                  style: TextStyle(color: Colors.black, fontSize: 16),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
