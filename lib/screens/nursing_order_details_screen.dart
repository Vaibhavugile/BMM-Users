import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

/// PDF
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

class NursingOrderDetailsScreen extends StatelessWidget {
  final String orderId;

  const NursingOrderDetailsScreen({
    super.key,
    required this.orderId,
  });

  /// ================= FORMATTERS =================

  String fmtCurrency(num v) =>
      "₹ ${v.toStringAsFixed(0)}";

  String fmtTimestamp(Timestamp? ts) {
    if (ts == null) return "—";
    final d = ts.toDate();
    return "${d.day}/${d.month}/${d.year}";
  }

  /// ================= ASSIGNED NURSES STREAM =================

  Stream<QuerySnapshot> nursesStream() {
    return FirebaseFirestore.instance
        .collection("staffAssignments")
        .where("orderId", isEqualTo: orderId)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final orderRef = FirebaseFirestore.instance
        .collection("nursingOrders")
        .doc(orderId);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),
      appBar: AppBar(
        title: const Text("Nursing Order"),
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

          final totals =
              Map<String, dynamic>.from(
                  data["totals"] ?? {});

          final payments =
              List<Map<String, dynamic>>.from(
                  data["payments"] ?? []);

          final double total =
              (totals["total"] ?? 0).toDouble();

          final double totalPaid =
              payments.fold(
            0.0,
            (sum, p) =>
                sum +
                (p["amount"] ?? 0).toDouble(),
          );

          final double balance =
              total - totalPaid;

          return ListView(
            padding:
                const EdgeInsets.all(18),
            children: [

              /// HEADER
              card(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      data["orderNo"] ?? "",
                      style:
                          const TextStyle(
                        fontSize: 20,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    statusBadge(
                        data["status"] ?? ""),
                    const SizedBox(height: 10),
                    rowText(
                      "Created",
                      fmtTimestamp(
                          data["createdAt"]),
                    ),
                  ],
                ),
              ),

              /// CUSTOMER
              card(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Customer",
                      style: titleStyle,
                    ),
                    const SizedBox(height: 10),
                    rowText(
                        "Name",
                        data["customerName"] ??
                            ""),
                    rowText(
                        "Address",
                        data["deliveryAddress"] ??
                            ""),
                  ],
                ),
              ),

              /// SERVICES
              const SizedBox(height: 10),
              const Text(
                "Services",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold),
              ),
              const SizedBox(height: 10),

              ...items.map((it) {
                return card(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        it["name"] ?? "",
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      rowText(
                          "Start",
                          it["expectedStartDate"] ??
                              "—"),
                      rowText(
                          "End",
                          it["expectedEndDate"] ??
                              "—"),
                      rowText(
                        "Amount",
                        fmtCurrency(
                            it["amount"] ?? 0),
                        bold: true,
                      ),
                    ],
                  ),
                );
              }),

              /// ASSIGNED NURSES
              const SizedBox(height: 15),
              const Text(
                "Assigned Nurses",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold),
              ),
              const SizedBox(height: 10),

              StreamBuilder<QuerySnapshot>(
                stream: nursesStream(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(
                        child:
                            CircularProgressIndicator());
                  }

                  final nurses =
                      snap.data!.docs;

                  if (nurses.isEmpty) {
                    return const Text(
                        "No nurses assigned");
                  }

                  return Column(
                    children:
                        nurses.map((d) {
                      final n =
                          d.data()
                              as Map<String,
                                  dynamic>;

                      final phone =
                          n["staffPhone"] ?? "";

                      return card(
                        child: ListTile(
                          leading:
                              const CircleAvatar(
                            child: Icon(
                                Icons.person),
                          ),
                          title: Text(
                              n["staffName"] ??
                                  ""),
                          subtitle: Text(
                            "${n["startDate"]} → ${n["endDate"]}",
                          ),
                          trailing: phone
                                  .toString()
                                  .isNotEmpty
                              ? IconButton(
                                  icon:
                                      const Icon(
                                          Icons.call),
                                  onPressed:
                                      () async {
                                    final uri =
                                        Uri.parse(
                                            "tel:$phone");
                                    if (await canLaunchUrl(
                                        uri)) {
                                      await launchUrl(
                                          uri);
                                    }
                                  },
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  );
                },
              ),

              /// BILLING
              const SizedBox(height: 15),
              const Text(
                "Billing Summary",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold),
              ),
              const SizedBox(height: 10),

              card(
                child: Column(
                  children: [
                    rowText(
                      "Subtotal",
                      fmtCurrency(
                          totals["subtotal"] ??
                              0),
                    ),
                    if ((totals[
                                "discountAmount"] ??
                            0) >
                        0)
                      rowText(
                        "Discount",
                        "- ${fmtCurrency(totals["discountAmount"])}",
                      ),
                    rowText(
                      "Tax",
                      fmtCurrency(
                          totals["taxTotal"] ??
                              0),
                    ),
                    const Divider(),
                    rowText(
                      "Total",
                      fmtCurrency(total),
                      bold: true,
                    ),
                  ],
                ),
              ),

              /// PAYMENTS
              const SizedBox(height: 15),
              const Text(
                "Payments",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold),
              ),
              const SizedBox(height: 10),

              card(
                child: Column(
                  children: [
                    rowText(
                      "Total Paid",
                      fmtCurrency(totalPaid),
                    ),
                    rowText(
                      "Balance",
                      fmtCurrency(balance),
                      bold: true,
                    ),
                  ],
                ),
              ),

              ...payments.map((p) {
                return card(
                  child: rowText(
                    p["method"] ??
                        "Payment",
                    fmtCurrency(
                        p["amount"] ?? 0),
                  ),
                );
              }),

              const SizedBox(height: 20),

              /// PDF BUTTON
              ElevatedButton.icon(
                icon: const Icon(
                    Icons.picture_as_pdf),
                label: const Text(
                    "Download Invoice"),
                onPressed: () =>
                    generateInvoice(
                        data,
                        items,
                        totals,
                        payments),
              ),

              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  /// ================= PDF =================

  Future<void> generateInvoice(
    Map<String, dynamic> order,
    List<Map<String, dynamic>> items,
    Map<String, dynamic> totals,
    List<Map<String, dynamic>> payments,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Padding(
            padding:
                const pw.EdgeInsets.all(
                    24),
            child: pw.Column(
              crossAxisAlignment:
                  pw.CrossAxisAlignment
                      .start,
              children: [

                pw.Text(
                  "NURSING SERVICE INVOICE",
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight:
                        pw.FontWeight.bold,
                  ),
                ),

                pw.SizedBox(height: 10),

                pw.Text(
                    "Order No: ${order["orderNo"] ?? ""}"),
                pw.Text(
                    "Customer: ${order["customerName"] ?? ""}"),
                pw.Text(
                    "Address: ${order["deliveryAddress"] ?? ""}"),

                pw.SizedBox(height: 20),

                pw.Text(
                  "Services",
                  style: pw.TextStyle(
                      fontWeight:
                          pw.FontWeight.bold),
                ),

                pw.SizedBox(height: 10),

                pw.Table.fromTextArray(
                  headers: [
                    "Service",
                    "Start",
                    "End",
                    "Amount"
                  ],
                  data: items.map((it) {
                    return [
                      it["name"] ?? "",
                      it["expectedStartDate"] ?? "",
                      it["expectedEndDate"] ?? "",
                      "₹ ${it["amount"] ?? 0}",
                    ];
                  }).toList(),
                ),

                pw.SizedBox(height: 20),

                pw.Divider(),

                pw.Row(
                  mainAxisAlignment:
                      pw.MainAxisAlignment
                          .spaceBetween,
                  children: [
                    pw.Text("Total",
                        style: pw.TextStyle(
                            fontWeight:
                                pw.FontWeight
                                    .bold)),
                    pw.Text(
                        "₹ ${totals["total"] ?? 0}",
                        style: pw.TextStyle(
                            fontWeight:
                                pw.FontWeight
                                    .bold)),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
        onLayout: (format) =>
            pdf.save());
  }

  /// ================= UI HELPERS =================

  Widget card({required Widget child}) {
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
              vertical: 6),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,
        children: [
          Text(l),
          Text(
            r,
            style: TextStyle(
              fontWeight: bold
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget statusBadge(String status) {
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
        color: color.withOpacity(0.15),
        borderRadius:
            BorderRadius.circular(20),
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
}

const titleStyle = TextStyle(
  fontWeight: FontWeight.bold,
  fontSize: 16,
);