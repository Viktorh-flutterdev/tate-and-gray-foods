import 'package:flutter/material.dart';
import 'package:grey_food_app/screen/location_screen.dart';
import 'package:grey_food_app/screen/order_screen.dart';
import 'package:grey_food_app/screen/user_profile_screen.dart';
import 'package:grey_food_app/widget/bottom_nav_bar.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    NearbyScreen(),
    OrderHistoryScreen(),
    AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}