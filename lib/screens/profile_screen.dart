import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});

  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),

      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection("customers")
              .doc(user?.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final data =
                snapshot.data!.data()
                    as Map<String, dynamic>? ??
                    {};

            final photoUrl = data["photoUrl"];

            return ListView(
              children: [

                /// ================= HEADER =================
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF1E88E5),
                        Color(0xFF42A5F5)
                      ],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [

                      /// PROFILE PHOTO
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: Colors.white,
                        backgroundImage:
                            photoUrl != null
                                ? NetworkImage(photoUrl)
                                : null,
                        child: photoUrl == null
                            ? const Icon(
                                Icons.person,
                                size: 40,
                                color: Color(0xFF1E88E5),
                              )
                            : null,
                      ),

                      const SizedBox(height: 12),

                      /// NAME
                      Text(
                        data["name"] ?? "Customer",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 4),

                      /// PHONE
                      Text(
                        user?.phoneNumber ?? "",
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// ================= PERSONAL INFO =================
                profileCard(
                  title: "Personal Info",
                  children: [
                    profileTile(
                      "Full Name",
                      data["name"] ?? "Not added",
                      Icons.person_outline,
                    ),
                    profileTile(
                      "Email",
                      data["email"] ?? "Not added",
                      Icons.email_outlined,
                    ),
                    profileTile(
                      "Phone",
                      user?.phoneNumber ?? "",
                      Icons.phone_outlined,
                    ),
                  ],
                ),

                /// ================= ADDRESS =================
                profileCard(
                  title: "Address",
                  children: [
                    profileTile(
                      "Delivery Address",
                      data["address"] ??
                          "Add your address",
                      Icons.location_on_outlined,
                    ),
                  ],
                ),

                /// ================= ACTIONS =================
                profileCard(
                  title: "Account",
                  children: [

                    /// EDIT PROFILE
                    actionTile(
                      "Edit Profile",
                      Icons.edit,
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditProfileScreen(
                                  existingData: data,
                                ),
                          ),
                        );
                      },
                    ),

                    /// LOGOUT
                    actionTile(
                      "Logout",
                      Icons.logout,
                      () async {
                        await FirebaseAuth.instance
                            .signOut();

                        Navigator.popUntil(
                          context,
                          (route) =>
                              route.isFirst,
                        );
                      },
                      isLogout: true,
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            );
          },
        ),
      ),
    );
  }

  /// ================= PROFILE CARD =================

  Widget profileCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: 18, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color:
                Colors.blue.withOpacity(0.08),
            blurRadius: 14,
            spreadRadius: 4,
          )
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  /// ================= INFO TILE =================

  Widget profileTile(
      String title,
      String value,
      IconData icon) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: const Color(0xFF1E88E5),
      ),
      title: Text(title),
      subtitle: Text(value),
    );
  }

  /// ================= ACTION TILE =================

  Widget actionTile(
    String title,
    IconData icon,
    VoidCallback onTap, {
    bool isLogout = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isLogout
            ? Colors.red
            : const Color(0xFF1E88E5),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isLogout
              ? Colors.red
              : null,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 14,
      ),
      onTap: onTap,
    );
  }
}