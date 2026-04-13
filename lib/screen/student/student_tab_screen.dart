import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:library_managment/screen/student/review_details_screen.dart';
import 'package:library_managment/screen/student/seat_selection_screen.dart';
import 'package:library_managment/utils/colors.dart';

import '../bottomNavBar/bottom_nav_bar.dart';
import 'add_student_screen.dart';

class RegisterStudentScreen extends StatefulWidget {
  const RegisterStudentScreen({super.key});

  @override
  State<RegisterStudentScreen> createState() => _RegisterStudentScreenState();
}

class _RegisterStudentScreenState extends State<RegisterStudentScreen> {
  int currentStep = 0;

  void nextStep() {
    if (currentStep < 2) {
      setState(() {
        currentStep++;
      });
    }
  }

  void submitForm(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Success"),
        content: const Text("Form Submitted Successfully ✅"),
        actions: [
          TextButton(
            onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const BottomNavBar(
                          initialIndex: 0,
                        ))),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  void previousStep() {
    if (currentStep > 0) {
      setState(() {
        currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text("Register Student",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
        centerTitle: false,
        actions: [
          TextButton.icon(
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {},
            icon: Icon(Icons.save, color: Colors.black, size: 18),
            label: const Text("Save",
                style: TextStyle(color: Colors.black, fontSize: 14)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            /// Stepper Header

            /// Step Content
            Expanded(
              child: IndexedStack(
                index: currentStep,
                children: [
                  AddStudentScreen(),
                  // SeatSelectionScreen(),
                  // ReviewDetailsScreen()
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Step Tabs Widget
class StepTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const StepTab({
    super.key,
    required this.icon,
    required this.label,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: active ? Colors.blue : Colors.grey),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: active ? Colors.blue : Colors.grey,
          ),
        ),
      ],
    );
  }
}
