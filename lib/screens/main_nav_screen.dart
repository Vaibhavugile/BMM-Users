import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'my_orders_screen.dart';
import 'profile_screen.dart';
import 'support_screen.dart';
class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  int currentIndex = 0;

  final screens = [
    HomeScreen(),
    MyOrdersScreen(),
    PlaceholderScreen(title: "Create Order"),
    SupportScreen(),
    ProfileScreen(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[currentIndex],

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              spreadRadius: 5,
            )
          ],
        ),

        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(22),
            topRight: Radius.circular(22),
          ),

          child: BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) {
              setState(() {
                currentIndex = index;
              });
            },

            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,

            selectedItemColor: const Color(0xFF1E88E5),
            unselectedItemColor: Colors.grey,

            selectedLabelStyle:
                const TextStyle(fontWeight: FontWeight.w600),

            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: "Home",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long),
                label: "Orders",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.add_circle, size: 32),
                label: "Create",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.support_agent),
                label: "Support",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// TEMP PLACEHOLDER SCREENS

class PlaceholderScreen extends StatelessWidget {
  final String title;

  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(
          "$title Screen Coming Soon",
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}