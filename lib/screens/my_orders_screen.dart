import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:async/async.dart';

import 'order_details_screen.dart';
import 'nursing_order_details_screen.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() =>
      _MyOrdersScreenState();
}

class _MyOrdersScreenState
    extends State<MyOrdersScreen> {
  String selectedFilter = "all";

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

  /// 🔥 COMBINED ORDERS STREAM
  Stream<List<Map<String, dynamic>>> allOrdersStream(
      String phone) async* {
    final equipmentStream = FirebaseFirestore.instance
        .collection("orders")
        .where("customerPhone", isEqualTo: phone)
        .snapshots();

    final nursingStream = FirebaseFirestore.instance
        .collection("nursingOrders")
        .where("customerPhone", isEqualTo: phone)
        .snapshots();

    await for (final combined in StreamZip([
      equipmentStream,
      nursingStream,
    ])) {
      final equipment = combined[0].docs.map((d) {
        return {
          "id": d.id,
          "type": "equipment",
          ...d.data(),
        };
      });

      final nursing = combined[1].docs.map((d) {
        return {
          "id": d.id,
          "type": "nursing",
          ...d.data(),
        };
      });

      yield [
        ...equipment,
        ...nursing,
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final localPhone =
        getLocalPhone(user?.phoneNumber);

    return Scaffold(
      backgroundColor:
          const Color(0xFFF6F9FF),

      appBar: AppBar(
        title: const Text("My Orders"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: Column(
        children: [

          /// ================= FILTER TABS =================
          Padding(
            padding:
                const EdgeInsets.symmetric(
                    horizontal: 18),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [
                filterChip("All", "all"),
                filterChip("Active", "active"),
                filterChip(
                    "Completed", "completed"),
                filterChip(
                    "Cancelled", "cancelled"),
              ],
            ),
          ),

          const SizedBox(height: 10),

          /// ================= ORDERS LIST =================
          Expanded(
            child: StreamBuilder<
                List<
                    Map<String,
                        dynamic>>>(
              stream: allOrdersStream(
                  localPhone),
              builder:
                  (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                      child:
                          CircularProgressIndicator());
                }

                final allOrders =
                    snapshot.data!;

                /// 🔥 APPLY FILTER
                final filteredOrders =
                    selectedFilter == "all"
                        ? allOrders
                        : allOrders
                            .where((o) =>
                                o["status"] ==
                                selectedFilter)
                            .toList();

                if (filteredOrders
                    .isEmpty) {
                  return const Center(
                    child: Text(
                      "No orders found",
                      style: TextStyle(
                          color:
                              Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding:
                      const EdgeInsets
                          .symmetric(
                              horizontal:
                                  18),
                  itemCount:
                      filteredOrders
                          .length,
                  itemBuilder:
                      (context, index) {
                    final o =
                        filteredOrders[
                            index];

                    return orderCard(
                      context: context,
                      orderId: o["id"],
                      orderNo:
                          o["orderNo"] ??
                              "",
                      status:
                          o["status"] ??
                              "",
                      total: o[
                                  "totals"]
                              ?["total"] ??
                          0,
                      type: o["type"],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// ================= FILTER CHIP =================

  Widget filterChip(
      String title, String value) {
    final isSelected =
        selectedFilter == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedFilter = value;
        });
      },
      child: AnimatedContainer(
        duration:
            const Duration(milliseconds: 250),
        padding:
            const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF1E88E5)
              : Colors.white,
          borderRadius:
              BorderRadius.circular(20),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: Colors.blue
                    .withOpacity(0.3),
                blurRadius: 8,
                spreadRadius: 2,
              )
          ],
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? Colors.white
                : Colors.black,
            fontWeight:
                FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  /// ================= ORDER CARD =================

  Widget orderCard({
    required BuildContext context,
    required String orderId,
    required String orderNo,
    required String status,
    required num total,
    required String type,
  }) {
    Color statusColor =
        Colors.orange;

    if (status == "active")
      statusColor = Colors.green;
    if (status == "completed")
      statusColor = Colors.grey;
    if (status == "cancelled")
      statusColor = Colors.red;

    return InkWell(
      borderRadius:
          BorderRadius.circular(20),
      onTap: () {

        /// 🔥 NAVIGATION BY TYPE
        if (type == "nursing") {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  NursingOrderDetailsScreen(
                      orderId: orderId),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  OrderDetailsScreen(
                      orderId: orderId),
            ),
          );
        }
      },
      child: Container(
        margin:
            const EdgeInsets.only(
                bottom: 14),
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
              offset:
                  const Offset(0, 6),
            )
          ],
        ),
        child: Row(
          children: [

            /// ICON
            Container(
              padding:
                  const EdgeInsets.all(
                      12),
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
                    BorderRadius
                        .circular(
                            14),
              ),
              child: Icon(
                type == "nursing"
                    ? Icons.health_and_safety
                    : Icons.receipt_long,
                color:
                    Colors.white,
                size: 22,
              ),
            ),

            const SizedBox(
                width: 14),

            /// INFO
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Text(
                    orderNo,
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight
                              .bold,
                      fontSize:
                          15,
                    ),
                  ),

                  const SizedBox(
                      height: 6),

                  /// TYPE
                  Text(
                    type == "nursing"
                        ? "Nursing Service"
                        : "Equipment",
                    style:
                        const TextStyle(
                      fontSize: 11,
                      color:
                          Colors.grey,
                    ),
                  ),

                  const SizedBox(
                      height: 6),

                  Container(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal:
                          10,
                      vertical: 3,
                    ),
                    decoration:
                        BoxDecoration(
                      color: statusColor
                          .withOpacity(
                              0.15),
                      borderRadius:
                          BorderRadius
                              .circular(
                                  20),
                    ),
                    child: Text(
                      status
                          .toUpperCase(),
                      style:
                          TextStyle(
                        color:
                            statusColor,
                        fontSize:
                            11,
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            /// TOTAL
            Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .end,
              children: [
                const Text(
                  "Total",
                  style: TextStyle(
                    fontSize: 11,
                    color:
                        Colors.grey,
                  ),
                ),
                Text(
                  "₹ $total",
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight
                            .bold,
                    fontSize:
                        15,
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