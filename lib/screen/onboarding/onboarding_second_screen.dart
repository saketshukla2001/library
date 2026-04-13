import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';



class OnboardingSecondScreen extends StatelessWidget {
  const OnboardingSecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: Image.asset(
              "assets/images/onboarding.png",
              fit: BoxFit.cover,
            ),
          ),

          // Skip button (top-right)
          Positioned(
            top: 50,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: const Text(
                "Skip",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // Center logo
          Positioned(
            top: 120,
            left: 0,
            right: 0,
            child: Center(
              child: CircleAvatar(
                radius: 55,
                backgroundColor: Colors.white,
                child: Image.asset(
                  "assets/images/logo.jpg",
                  height: 70,
                ),
              ),
            ),
          ),

          // Bottom card container
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipRRect(
              borderRadius: BorderRadius.only(topRight: Radius.circular(60), topLeft: Radius.circular(60)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  height: 400,
                  // margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
                  decoration: BoxDecoration(
                    // color: Colors.transparent.withOpacity(0.40),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 20,
                            spreadRadius: 2,
                            offset: Offset(0, 8)
                        )
                      ]

                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title with emoji
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text("📲 ",
                              style: TextStyle(fontSize: 22)),
                          Text(
                            "Smarter Member\nEngagement",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 35,
                              color: Colors.white,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Description
                      const Text(
                        "Empower your library with -\n Ultimate dil-in-one for managing\nmembers,seat attendancem,.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),

                      const SizedBox(height: 20),

                      // Dots indicator
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildDot(false),
                          _buildDot(true),
                          _buildDot(false),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Next Button
                      // Align(
                      //   alignment: Alignment.centerRight,
                      //   child: Container(
                      //     decoration: BoxDecoration(
                      //       gradient: const LinearGradient(
                      //         colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                      //       ),
                      //       borderRadius: BorderRadius.circular(30),
                      //     ),
                      //     child: ElevatedButton(
                      //       style: ElevatedButton.styleFrom(
                      //         backgroundColor: Colors.transparent,
                      //         shadowColor: Colors.transparent,
                      //         padding: const EdgeInsets.symmetric(
                      //             horizontal: 28, vertical: 12),
                      //         shape: RoundedRectangleBorder(
                      //           borderRadius: BorderRadius.circular(30),
                      //         ),
                      //       ),
                      //       onPressed: () {
                      //         Navigator.pushNamed(context, AppRoutes.onboarding3);
                      //       },
                      //       child: const Text(
                      //         "Next",
                      //         style: TextStyle(fontSize: 16, color: Colors.white),
                      //       ),
                      //     ),
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Dot indicator widget
  static Widget _buildDot(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isActive ? 20 : 8,
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.grey,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}
