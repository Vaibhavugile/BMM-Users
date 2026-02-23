import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'my_orders_screen.dart';
import 'profile_screen.dart';
import 'support_screen.dart';

class MainNavScreen extends StatefulWidget {
  const MainNavScreen({super.key});

  @override
  State<MainNavScreen> createState() =>
      _MainNavScreenState();
}

class _MainNavScreenState
    extends State<MainNavScreen> {

  int currentIndex = 0;

  /// ✅ KEEP SCREENS CONST (better performance)
final List<Widget> screens = [
  HomeScreen(),
  MyOrdersScreen(),
  const CreateOrderPlaceholder(),
  SupportScreen(),
  ProfileScreen(),
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      /// ================= BODY =================
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),

      /// ================= NAVBAR =================
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withOpacity(0.08),
              blurRadius: 20,
              spreadRadius: 5,
            )
          ],
        ),

        child: ClipRRect(
          borderRadius:
              const BorderRadius.only(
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

            type:
                BottomNavigationBarType
                    .fixed,

            backgroundColor:
                Colors.white,

            selectedItemColor:
                const Color(0xFF1E88E5),

            unselectedItemColor:
                Colors.grey,

            selectedLabelStyle:
                const TextStyle(
              fontWeight:
                  FontWeight.w600,
            ),

            items: const [

              /// HOME
              BottomNavigationBarItem(
                icon:
                    Icon(Icons.home_rounded),
                label: "Home",
              ),

              /// ORDERS
              BottomNavigationBarItem(
                icon: Icon(
                    Icons.receipt_long),
                label: "Orders",
              ),

              /// CREATE
              BottomNavigationBarItem(
                icon: Icon(
                  Icons.add_circle,
                  size: 32,
                ),
                label: "Create",
              ),

              /// SUPPORT
              BottomNavigationBarItem(
                icon: Icon(Icons
                    .support_agent),
                label: "Support",
              ),

              /// PROFILE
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

/* =====================================================
   CREATE ORDER PLACEHOLDER (Temp Screen)
===================================================== */

class CreateOrderPlaceholder
    extends StatelessWidget {
  const CreateOrderPlaceholder({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Create Order"),
      ),

      body: const Center(
        child: Text(
          "Create Order Screen Coming Soon",
          style: TextStyle(
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}