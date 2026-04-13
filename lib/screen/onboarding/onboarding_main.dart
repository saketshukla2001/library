import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../home/home_screen.dart';
import 'onboarding_first_screen.dart';
import 'onboarding_second_screen.dart';
import 'onboarding_third_screen.dart';

class OnboardingMain extends StatefulWidget {
  @override
  _OnboardingMainState createState() => _OnboardingMainState();
}

class _OnboardingMainState extends State<OnboardingMain> {
  final PageController _controller = PageController();
  int currentIndex = 0;

  // Apni screens list me add kar
  final List<Widget> pages = [
    OnboardingFirstScreen(),
    OnboardingSecondScreen(),
    OnboardingThirdScreen(),
  ];

  void nextPage() {
    if (currentIndex < pages.length - 1) {
      _controller.nextPage(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Last page ke baad -> Home/Login screen open kar
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (index) {
              setState(() => currentIndex = index);
            },
            children: pages,
          ),
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Skip button
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.login);
                  },
                  child: Text("Skip"),
                ),

                // Next / Get Started button
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: nextPage,
                      child: Text(
                        currentIndex == pages.length - 1 ? "Get Started" : "Next",
                          style: TextStyle(fontSize: 16, color: Colors.white)
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Example placeholder screens
class Onboard1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Onboarding Screen 1"));
  }
}

class Onboard2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Onboarding Screen 2"));
  }
}

class Onboard3 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(child: Text("Onboarding Screen 3"));
  }
}

// Example Home Screen

