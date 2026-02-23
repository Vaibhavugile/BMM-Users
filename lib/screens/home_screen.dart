import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'order_details_screen.dart';
import 'nursing_order_details_screen.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  final user = FirebaseAuth.instance.currentUser;

  /// 🔥 Convert +91XXXXXXXXXX → 10 digit
  String getLocalPhone(String? phone) {
    if (phone == null) return "";

    if (phone.startsWith("+91")) {
      return phone.substring(3);
    }

    if (phone.length > 10) {
      return phone.substring(phone.length - 10);
    }

    return phone;
  }

  String fmtCurrency(num v) =>
      "₹ ${v.toStringAsFixed(0)}";

  @override
  Widget build(BuildContext context) {
    final localPhone =
        getLocalPhone(user?.phoneNumber);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),
      body: SafeArea(
        child: Column(
          children: [

            /// ================= HEADER =================
            Container(
              padding: const EdgeInsets.all(20),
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
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.local_hospital,
                        color: Color(0xFF1E88E5)),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Welcome",
                          style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14),
                        ),
                        Text(
                          user?.phoneNumber ?? "",
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight:
                                  FontWeight.bold,
                              fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      await FirebaseAuth.instance
                          .signOut();
                    },
                    icon: const Icon(Icons.logout,
                        color: Colors.white),
                  )
                ],
              ),
            ),

            const SizedBox(height: 15),

            /// ================= BODY =================
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: ListView(
                  children: [

                    /// -------- SERVICES --------
                    const Text(
                      "Our Services",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold),
                    ),

                    const SizedBox(height: 12),

                    GridView.count(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.1,
                      children: [
                        serviceCard(Icons.medical_services,
                            "Equipment"),
                        serviceCard(Icons.health_and_safety,
                            "Nursing"),
                        serviceCard(Icons.local_hospital,
                            "ICU Setup"),
                        serviceCard(Icons.local_shipping,
                            "Ambulance"),
                      ],
                    ),

                    const SizedBox(height: 25),

                    /// -------- ACTIVE ORDERS --------
                    const Text(
                      "Your Active Orders",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                              FontWeight.bold),
                    ),

                    const SizedBox(height: 12),

                    /// EQUIPMENT ORDERS
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore
                          .instance
                          .collection("orders")
                          .where("customerPhone",
                              isEqualTo: localPhone)
                          .where("status",
                              whereIn: ["active", "assigned"])
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child:
                                  CircularProgressIndicator());
                        }

                        final orders =
                            snapshot.data!.docs;

                        return Column(
                          children: orders.map((doc) {
                            final data =
                                doc.data()
                                    as Map<String, dynamic>;

                            return orderCard(
                              context: context,
                              orderId: doc.id,
                              orderNo:
                                  data["orderNo"] ?? "",
                              status:
                                  data["status"] ?? "",
                              total: (data["totals"]
                                          ?["total"] ??
                                      0)
                                  .toDouble(),
                              isNursing: false,
                            );
                          }).toList(),
                        );
                      },
                    ),

                    /// NURSING ORDERS
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore
                          .instance
                          .collection("nursingOrders")
                          .where("customerPhone",
                              isEqualTo: localPhone)
                          .where("status",
                              whereIn: ["active", "assigned"])
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const SizedBox();
                        }

                        final orders =
                            snapshot.data!.docs;

                        return Column(
                          children: orders.map((doc) {
                            final data =
                                doc.data()
                                    as Map<String, dynamic>;

                            return orderCard(
                              context: context,
                              orderId: doc.id,
                              orderNo:
                                  data["orderNo"] ?? "",
                              status:
                                  data["status"] ?? "",
                              total: (data["totals"]
                                          ?["total"] ??
                                      0)
                                  .toDouble(),
                              isNursing: true,
                            );
                          }).toList(),
                        );
                      },
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  /// ================= SERVICE CARD =================

  Widget serviceCard(
      IconData icon, String title) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color:
                Colors.blue.withOpacity(0.08),
            blurRadius: 12,
            spreadRadius: 4,
          )
        ],
      ),
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Icon(icon,
              size: 32,
              color:
                  const Color(0xFF1E88E5)),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
                fontWeight:
                    FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// ================= ORDER CARD =================

  Widget orderCard({
    required BuildContext context,
    required String orderId,
    required String orderNo,
    required String status,
    required double total,
    required bool isNursing,
  }) {
    Color statusColor = Colors.orange;

    if (status == "active") statusColor = Colors.green;
    if (status == "completed") statusColor = Colors.grey;
    if (status == "cancelled") statusColor = Colors.red;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => isNursing
                ? NursingOrderDetailsScreen(
                    orderId: orderId)
                : OrderDetailsScreen(
                    orderId: orderId),
          ),
        );
      },
      child: Container(
        margin:
            const EdgeInsets.only(bottom: 14),
        padding:
            const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.blue
                  .withOpacity(0.08),
              blurRadius: 14,
              spreadRadius: 4,
              offset: const Offset(0, 6),
            )
          ],
        ),
        child: Row(
          children: [

            Container(
              padding:
                  const EdgeInsets.all(12),
              decoration:
                  BoxDecoration(
                gradient:
                    const LinearGradient(
                  colors: [
                    Color(0xFF1E88E5),
                    Color(0xFF42A5F5),
                  ],
                ),
                borderRadius:
                    BorderRadius.circular(14),
              ),
              child: Icon(
                isNursing
                    ? Icons.health_and_safety
                    : Icons.receipt_long,
                color: Colors.white,
                size: 22,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    orderNo,
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3),
                    decoration:
                        BoxDecoration(
                      color: statusColor
                          .withOpacity(0.15),
                      borderRadius:
                          BorderRadius.circular(
                              20),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.end,
              children: [
                const Text(
                  "Total",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  fmtCurrency(total),
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}