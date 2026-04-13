import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:library_managment/screen/payments/payment_screen.dart';
import 'package:library_managment/screen/sideBar/sidebar_screen.dart';
import 'package:library_managment/screen/student/student_list_screen.dart';

import '../home/home_screen.dart';
import '../student/student_tab_screen.dart';


class BottomNavBar extends StatefulWidget {
  final int initialIndex;

  const BottomNavBar({super.key, this.initialIndex = 0});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();

    if (widget.initialIndex >= _pages.length) {
      _currentIndex = 0;
    } else {
      _currentIndex = widget.initialIndex;
    }
  }

  final List<Widget> _pages = [
    HomeScreen(),
    StudentListScreen(),
    SidebarScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _pages[_currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _currentIndex,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,

        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: "Students",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
