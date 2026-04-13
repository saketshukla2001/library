import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:library_managment/screen/student/student_details_screen.dart';
import 'package:library_managment/screen/student/student_tab_screen.dart';
import 'package:library_managment/shimmer/student_list_shimmer.dart';
import 'package:library_managment/utils/app_constant.dart';
import 'package:library_managment/utils/colors.dart';
import '../../data/controller/student/student_controller.dart';

class StudentListScreen extends StatefulWidget {
  StudentListScreen({super.key});

  @override
  State<StudentListScreen> createState() => _StudentListScreenState();
}

class _StudentListScreenState extends State<StudentListScreen> {
  final StudentController studentController = Get.put(StudentController());
  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final storage = GetStorage();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      studentController.getAllStudents();
    });
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        //studentController.getAllStudents(loadMore: true);
        if (searchController.text.isNotEmpty) {
          studentController.getAllStudents(loadMore: true);
        } else {
          studentController.getAllStudents(loadMore: true);
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "--";
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return "--";
    }
  }

  /// Create a base URL for storage images:
  String storageBase() {
    final base = AppConstat.baseUrl ?? '';
    if (base.contains('/api')) {
      return base.split('/api').first;
    }
    return base;
  }

  /// Resolve image widget safely.
  /// If profilePath is empty or invalid, show placeholder.
  Widget _buildAvatar(String? profilePath, String baseForImages) {
    final placeholder = const Icon(Icons.person, color: Colors.white, size: 28);

    if (profilePath == null || profilePath.trim().isEmpty) {
      return CircleAvatar(
          radius: 25, backgroundColor: Colors.redAccent, child: placeholder);
    }

    final trimmed = profilePath.trim();

    // If full URL
    final uri = Uri.tryParse(trimmed);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      return CircleAvatar(
        radius: 25,
        backgroundColor: Colors.redAccent,
        child: ClipOval(
          child: Image.network(
            trimmed,
            width: 30,
            height: 30,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => placeholder,
          ),
        ),
      );
    }

    // If device file path
    if (trimmed.startsWith('/') || trimmed.startsWith('file://')) {
      String path = trimmed.startsWith('file://')
          ? trimmed.replaceFirst('file://', '')
          : trimmed;
      final file = File(path);
      if (file.existsSync()) {
        return CircleAvatar(
          radius: 25,
          backgroundColor: Colors.redAccent,
          child: ClipOval(
              child: Image.file(file,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => placeholder)),
        );
      } else {
        return CircleAvatar(
            radius: 25, backgroundColor: Colors.redAccent, child: placeholder);
      }
    }

    // Otherwise treat as relative storage path from backend
    String base = baseForImages;
    if (base.endsWith('/')) base = base.substring(0, base.length - 1);
    String candidate = trimmed;
    if (candidate.startsWith('/')) candidate = candidate.substring(1);
    if (!candidate.toLowerCase().startsWith('storage/') &&
        !candidate.toLowerCase().startsWith('http')) {
      candidate = 'storage/$candidate';
    }
    final fullUrl = '$base/$candidate';
    final parsed = Uri.tryParse(fullUrl);
    if (parsed != null &&
        (parsed.scheme == 'http' || parsed.scheme == 'https')) {
      return CircleAvatar(
        radius: 25,
        backgroundColor: Colors.transparent,
        child: ClipOval(
          child: Image.network(
            fullUrl,
            width: 30,
            height: 30,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stack) => placeholder,
          ),
        ),
      );
    }

    return CircleAvatar(
        radius: 25, backgroundColor: Colors.redAccent, child: placeholder);
  }

  /// Pull-to-refresh handler
  Future<void> _handleRefresh() async {
    try {
      await studentController.getAllStudents();
      // small feedback
      if (studentController.errorMessage.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Students refreshed'),
                duration: Duration(seconds: 1)),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    'Refresh failed: ${studentController.errorMessage.value}'),
                duration: Duration(seconds: 2)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Refresh failed: $e'),
              duration: Duration(seconds: 2)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vendorId = storage.read('vendor_id');
    print("Vendor Puri Id: $vendorId");

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Student List",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: TextButton.icon(
              onPressed: () {
                Get.to(() => RegisterStudentScreen());
              },
              icon: const Icon(Icons.add, color: Colors.black),
              label: const Text(
                "Add",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search by name, email, or phone...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFFFF3E0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                final text = value.trim();

                if (text.isEmpty) {
                  studentController.getAllStudents();
                } else {
                  studentController.searchStudents(text);
                }
              },
            ),
          ),

          // Student list with search + refresh
          Expanded(
            child: Obx(() {
              if (studentController.isLoading.value) {
                return const Center(child: StudentListShimmer());
              }

              if (studentController.errorMessage.isNotEmpty) {
                return Center(
                  child: Text(
                    studentController.errorMessage.value,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                );
              }

              // map nullable fields safely and filter
              final allStudents = studentController.students;

              final filteredStudents = allStudents;

              if (filteredStudents.isEmpty) {
                return RefreshIndicator(
                  onRefresh: _handleRefresh,
                  color: Colors.orangeAccent,
                  backgroundColor: Colors.white,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 60),
                      Center(child: Text("No students found.")),
                    ],
                  ),
                );
              }

              final baseForImages = storageBase();

              return RefreshIndicator(
                onRefresh: _handleRefresh,
                color: Colors.orangeAccent,
                backgroundColor: Colors.white,
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(8),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: filteredStudents.length + (studentController.isMoreLoading.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= filteredStudents.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    final student = filteredStudents[index];

                    final profilePath = student.profileImage ?? '';

                    return Card(
                      color: const Color(0xFFFFF3E0),
                      margin: const EdgeInsets.symmetric(
                          vertical: 5, horizontal: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 3,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(10),
                        leading: _buildAvatar(profilePath, baseForImages),
                        title: Text(
                          student.name ?? "Unknown",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                              fontSize: 14),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "📧 ${student.email ?? "No Email"}",
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              "📞 ${student.phone ?? "No Phone"}",
                              style: TextStyle(fontSize: 12),
                            ),
                            Text(
                              "📅 Joined: ${formatDate(student.enrollmentDate)}",
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios,
                            size: 16, color: Colors.black54),
                        onTap: () {
                          Get.to(() => StudentDetailScreen(student: student));
                        },
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
