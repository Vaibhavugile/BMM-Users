import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';

class OrderDetailsScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
  });

  String fmtCurrency(num v) => "₹ ${v.toStringAsFixed(0)}";

  String fmtTimestamp(Timestamp? ts) {
    if (ts == null) return "—";
    final d = ts.toDate();
    return "${d.day}/${d.month}/${d.year}";
  }

  /// DELIVERY STREAM
  Stream<DocumentSnapshot>? _deliveryStream(
      Map<String, dynamic> order) {
    final type = order["deliveryType"] ?? "pickup";

    final deliveryId = type == "return"
        ? order["returnDeliveryId"]
        : order["pickupDeliveryId"];

    if (deliveryId == null) return null;

    return FirebaseFirestore.instance
        .collection("deliveries")
        .doc(deliveryId)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final orderRef = FirebaseFirestore.instance
        .collection("orders")
        .doc(orderId);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),
      appBar: AppBar(
        title: const Text("Order Details"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: orderRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator());
          }

          final data =
              snapshot.data!.data() as Map<String, dynamic>?;

          if (data == null) {
            return const Center(
                child: Text("Order not found"));
          }

          final items =
              List<Map<String, dynamic>>.from(
                  data["items"] ?? []);

          final totals = data["totals"] ?? {};
          final total = totals["total"] ?? 0;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [

              /// ================= HEADER =================
              card(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      data["orderNo"] ?? "",
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    statusBadge(
                        data["status"] ?? ""),
                    const SizedBox(height: 10),
                    rowText(
                        "Created",
                        fmtTimestamp(
                            data["createdAt"])),
                  ],
                ),
              ),

              /// ================= CUSTOMER =================
              card(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text("Customer",
                        style: titleStyle),
                    const SizedBox(height: 10),
                    rowText("Name",
                        data["customerName"] ?? ""),
                    rowText("Phone",
                        data["customerPhone"] ?? ""),
                    rowText("Address",
                        data["deliveryAddress"] ??
                            ""),
                  ],
                ),
              ),

              /// ================= DELIVERY =================
              card(
                child: StreamBuilder<
                    DocumentSnapshot>(
                  stream:
                      _deliveryStream(data),
                  builder:
                      (context, snap) {
                    if (!snap.hasData ||
                        snap.data!.data() ==
                            null) {
                      return const Text(
                          "No delivery assigned");
                    }

                    final delivery =
                        snap.data!.data()
                            as Map<
                                String,
                                dynamic>;

                    final status =
                        delivery["status"] ??
                            "assigned";

                    final drivers =
                        List<
                            Map<String,
                                dynamic>>.from(
                      delivery[
                              "assignedDrivers"] ??
                          [],
                    );

                    return Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        const Text(
                          "Delivery Details",
                          style:
                              titleStyle,
                        ),
                        const SizedBox(
                            height: 10),
                        deliveryStatusBadge(
                            status),
                        const SizedBox(
                            height: 12),
                        deliveryTimeline(
                            status),
                        const SizedBox(
                            height: 12),
                        rowText(
                            "Pickup",
                            delivery[
                                    "pickupAddress"] ??
                                "—"),
                        rowText(
                            "Drop",
                            delivery[
                                    "dropAddress"] ??
                                "—"),
                        const SizedBox(
                            height: 10),
                        if (drivers
                            .isNotEmpty)
                          ...drivers.map(
                              (d) =>
                                  driverCard(
                                      d)),
                      ],
                    );
                  },
                ),
              ),

              /// ================= SERVICES =================
              const SizedBox(height: 10),
              const Text("Services",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold)),
              const SizedBox(height: 10),

              card(
                child: Column(
                  children: items.map((it) {
                    final productId =
                        it["productId"];

                    return FutureBuilder<
                        DocumentSnapshot>(
                      future: FirebaseFirestore
                          .instance
                          .collection(
                              "products")
                          .doc(productId)
                          .get(),
                      builder:
                          (context, snap) {
                        String productName =
                            "Product";

                        if (snap.hasData &&
                            snap.data!
                                    .data() !=
                                null) {
                          final product =
                              snap.data!
                                      .data()
                                  as Map<
                                      String,
                                      dynamic>;

                          productName =
                              product["name"] ??
                                  product[
                                      "title"] ??
                                  "Product";
                        }

                        return Column(
                          children: [

                            /// PRODUCT ROW
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [

                                Container(
                                  height: 40,
                                  width: 40,
                                  decoration:
                                      BoxDecoration(
                                    color: const Color(
                                            0xFF1E88E5)
                                        .withOpacity(
                                            0.1),
                                    borderRadius:
                                        BorderRadius
                                            .circular(
                                                10),
                                  ),
                                  child: const Icon(
                                    Icons
                                        .medical_services,
                                    color: Color(
                                        0xFF1E88E5),
                                  ),
                                ),

                                const SizedBox(
                                    width: 12),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                    children: [
                                      Text(
                                        productName,
                                        style:
                                            const TextStyle(
                                          fontWeight:
                                              FontWeight
                                                  .bold,
                                        ),
                                      ),

                                      const SizedBox(
                                          height:
                                              4),

                                      /// 🔥 RENTAL DATES BACK
                                      rowText(
                                        "Start Date",
                                        it["expectedStartDate"] ??
                                            "—",
                                      ),
                                      rowText(
                                        "End Date",
                                        it["expectedEndDate"] ??
                                            "—",
                                      ),

                                      rowText(
                                        "Qty",
                                        "${it["qty"] ?? 0}",
                                      ),
                                    ],
                                  ),
                                ),

                                Text(
                                  fmtCurrency(
                                      it["amount"] ??
                                          0),
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight
                                            .bold,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                                height: 10),

                            rowText(
                              "Rate",
                              fmtCurrency(
                                  it["rate"] ??
                                      0),
                            ),

                            const Divider(),
                          ],
                        );
                      },
                    );
                  }).toList(),
                ),
              ),

              /// ================= BILLING =================
              const SizedBox(height: 15),
              const Text("Billing Summary",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold)),
              const SizedBox(height: 10),

              card(
                child: Column(
                  children: [
                    rowText(
                        "Subtotal",
                        fmtCurrency(
                            totals["subtotal"] ??
                                0)),
                    rowText(
                        "Tax",
                        fmtCurrency(
                            totals["totalTax"] ??
                                0)),
                    const Divider(),
                    rowText(
                      "Total",
                      fmtCurrency(total),
                      bold: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// ================= INVOICE =================
              ElevatedButton.icon(
                icon: const Icon(
                    Icons.picture_as_pdf),
                label: const Text(
                    "Download Invoice"),
                onPressed: () =>
                    generateInvoice(
                        data,
                        items,
                        totals),
              ),

              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  /// ================= DRIVER =================
  Widget driverCard(
      Map<String, dynamic> d) {
    final phone =
        d["phone"] ?? "";

    return ListTile(
      leading:
          const Icon(Icons.person),
      title: Text(d["name"] ?? ""),
      subtitle: Text(phone),
      trailing: IconButton(
        icon: const Icon(Icons.call),
        onPressed: () async {
          final uri =
              Uri.parse("tel:$phone");
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri);
          }
        },
      ),
    );
  }

  /// ================= INVOICE =================
 Future<void> generateInvoice(
  Map<String, dynamic> order,
  List items,
  Map totals,
) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) {
        return [

          /// ================= HEADER =================
          pw.Row(
            mainAxisAlignment:
                pw.MainAxisAlignment.spaceBetween,
            children: [

              pw.Column(
                crossAxisAlignment:
                    pw.CrossAxisAlignment.start,
                children: [

                  pw.Text(
                    "BookMyMedicare Pvt. Ltd.",
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),

                  pw.Text(
                    "Every time, Anywhere at your service",
                    style: const pw.TextStyle(
                      fontSize: 10,
                    ),
                  ),

                  pw.SizedBox(height: 6),

                  pw.Text(
                    "102, Garden View CHS, Dahisar East, Mumbai",
                    style: const pw.TextStyle(fontSize: 9),
                  ),

                  pw.Text(
                    "GSTIN: 27AAJCB5669E1ZF",
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),

              pw.Text(
                "INVOICE",
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),

          pw.Divider(),

          /// ================= ORDER INFO =================
          pw.SizedBox(height: 10),

          pw.Text(
            "Order No: ${order["orderNo"]}",
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.Text(
            "Customer: ${order["customerName"]}",
          ),

          pw.Text(
            "Phone: ${order["customerPhone"]}",
          ),

          pw.Text(
            "Address: ${order["deliveryAddress"]}",
          ),

          pw.SizedBox(height: 20),

          /// ================= PRODUCT TABLE =================
          pw.Table.fromTextArray(
            border: pw.TableBorder.all(),
            headers: [
              "Sr No",
              "Item",
              "Qty",
              "Rate",
              "Start",
              "End",
              "Amount"
            ],
            data: List.generate(
              items.length,
              (index) {
                final it = items[index];

                return [
                  "${index + 1}",
                  it["name"] ?? "Product",
                  it["qty"].toString(),
                  "₹ ${it["rate"]}",
                  it["expectedStartDate"] ?? "-",
                  it["expectedEndDate"] ?? "-",
                  "₹ ${it["amount"]}",
                ];
              },
            ),
          ),

          pw.SizedBox(height: 20),

          /// ================= TOTAL =================
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              crossAxisAlignment:
                  pw.CrossAxisAlignment.start,
              children: [

                pw.Text(
                  "Subtotal : ₹ ${totals["subtotal"] ?? 0}",
                ),

                pw.Text(
                  "Tax : ₹ ${totals["totalTax"] ?? 0}",
                ),

                pw.Divider(),

                pw.Text(
                  "TOTAL : ₹ ${totals["total"] ?? 0}",
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 25),

          /// ================= NOTES =================
          pw.Text(
            "Kindly Note:",
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.Bullet(
              text:
                  "Transportation & installation charges extra."),

          pw.Bullet(
              text:
                  "Equipment charges are NON-REFUNDABLE."),

          pw.Bullet(
              text:
                  "Payments to be done in advance."),

          pw.SizedBox(height: 20),

          /// ================= BANK DETAILS =================
          pw.Text(
            "Account Details:",
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.Text(
              "Name: BOOKMYMEDICARE PRIVATE LIMITED"),
          pw.Text("A/C No: 0108261810594"),
          pw.Text("IFSC: CNRB0000108"),
          pw.Text("Branch: FORT MAIN"),

          pw.SizedBox(height: 30),

          pw.Text("Regards,"),
          pw.Text("BOOKMYMEDICARE TEAM"),
        ];
      },
    ),
  );

  await Printing.layoutPdf(
    onLayout: (format) => pdf.save(),
  );
}

  /// ================= UI HELPERS =================

  Widget card(
      {required Widget child}) {
    return Container(
      margin:
          const EdgeInsets.only(
              bottom: 12),
      padding:
          const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
                18),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(0.05),
            blurRadius: 10,
          )
        ],
      ),
      child: child,
    );
  }

  Widget rowText(
    String l,
    String r, {
    bool bold = false,
  }) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
              vertical: 4),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(l),
          Text(r,
              style: TextStyle(
                  fontWeight: bold
                      ? FontWeight
                          .bold
                      : FontWeight
                          .normal)),
        ],
      ),
    );
  }

  Widget statusBadge(
      String status) {
    Color color = Colors.orange;

    if (status == "active")
      color = Colors.green;
    if (status == "completed")
      color = Colors.grey;
    if (status == "cancelled")
      color = Colors.red;

    return Container(
      padding:
          const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4),
      decoration: BoxDecoration(
        color:
            color.withOpacity(
                0.15),
        borderRadius:
            BorderRadius.circular(
                20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight:
              FontWeight.bold,
        ),
      ),
    );
  }

  Widget deliveryStatusBadge(
      String status) {
    Color color = Colors.orange;

    switch (status) {
      case "accepted":
        color = Colors.blue;
        break;
      case "in_transit":
        color =
            Colors.deepPurple;
        break;
      case "delivered":
        color = Colors.green;
        break;
      case "completed":
        color = Colors.grey;
        break;
    }

    return Container(
      padding:
          const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6),
      decoration: BoxDecoration(
        color:
            color.withOpacity(
                0.15),
        borderRadius:
            BorderRadius.circular(
                20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight:
              FontWeight.bold,
        ),
      ),
    );
  }

  /// DELIVERY TIMELINE
  Widget deliveryTimeline(
      String status) {
    final steps = [
      "assigned",
      "accepted",
      "in_transit",
      "delivered",
      "completed"
    ];

    int current =
        steps.indexOf(status);
    if (current == -1)
      current = 0;

    return Row(
      children: steps.map((s) {
        final done =
            steps.indexOf(s) <=
                current;

        return Expanded(
          child: Column(
            children: [
              CircleAvatar(
                radius: 10,
                backgroundColor: done
                    ? Colors.blue
                    : Colors.grey,
              ),
              Text(
                s.replaceAll(
                    "_", " "),
                style: const TextStyle(
                    fontSize: 10),
              )
            ],
          ),
        );
      }).toList(),
    );
  }
}

const titleStyle = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 16,
);