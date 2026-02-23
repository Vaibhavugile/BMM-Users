import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  /// ===== CONTACT ACTIONS =====

  Future<void> callSupport() async {
    final Uri url = Uri.parse("tel:+919999999999");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> whatsappSupport() async {
    final Uri url = Uri.parse(
        "https://wa.me/919999999999?text=Hello%20Support");
    if (await canLaunchUrl(url)) {
      await launchUrl(url,
          mode: LaunchMode.externalApplication);
    }
  }

  Future<void> emailSupport() async {
    final Uri url = Uri.parse(
        "mailto:support@yourcompany.com?subject=Support%20Request");
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),

      appBar: AppBar(
        title: const Text("Support"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [

          /// ================= HEADER =================
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF1E88E5),
                  Color(0xFF42A5F5),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: const [
                Icon(Icons.support_agent,
                    color: Colors.white, size: 40),
                SizedBox(height: 10),
                Text(
                  "How can we help you?",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Our team is available 24/7",
                  style: TextStyle(
                      color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// ================= CONTACT OPTIONS =================
          supportCard(
            icon: Icons.call,
            title: "Call Support",
            subtitle: "Talk directly to our executive",
            color: Colors.green,
            onTap: callSupport,
          ),

          supportCard(
            icon: Icons.chat,
            title: "WhatsApp Chat",
            subtitle: "Instant help on WhatsApp",
            color: Colors.teal,
            onTap: whatsappSupport,
          ),

          supportCard(
            icon: Icons.email,
            title: "Email Support",
            subtitle: "support@yourcompany.com",
            color: Colors.orange,
            onTap: emailSupport,
          ),

          supportCard(
            icon: Icons.confirmation_number,
            title: "Raise a Ticket",
            subtitle: "Create support request",
            color: Colors.purple,
            onTap: () {
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(
                content: Text("Ticket system coming soon"),
              ));
            },
          ),

          const SizedBox(height: 20),

          /// ================= FAQ =================
          const Text(
            "Frequently Asked Questions",
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          faqTile(
            "How to place an order?",
            "Go to Home → Select service → Fill details → Submit.",
          ),

          faqTile(
            "How to cancel order?",
            "Open Orders → Select order → Cancel.",
          ),

          faqTile(
            "Refund policy?",
            "Refunds are processed within 5–7 working days.",
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  /// ================= SUPPORT CARD =================

  Widget supportCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 12,
              spreadRadius: 3,
            )
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor:
                  color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                size: 14)
          ],
        ),
      ),
    );
  }

  /// ================= FAQ TILE =================

  Widget faqTile(String q, String a) {
    return ExpansionTile(
      title: Text(q),
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            a,
            style: const TextStyle(
                color: Colors.grey),
          ),
        )
      ],
    );
  }
}