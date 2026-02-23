import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'otp_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phoneController = TextEditingController();
  bool loading = false;

  void sendOtp() async {
  String rawPhone = phoneController.text;

  /// 🔹 CLEAN NUMBER
  String phone =
      rawPhone.replaceAll(" ", "").trim();

  debugPrint("📱 Raw Input: $rawPhone");
  debugPrint("📱 Cleaned Input: $phone");

  if (phone.length < 10) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Enter valid phone number"),
      ),
    );
    return;
  }

  String finalPhone = "+91$phone";

  debugPrint("📡 Sending OTP to: $finalPhone");

  setState(() => loading = true);

  await FirebaseAuth.instance.verifyPhoneNumber(
    phoneNumber: finalPhone,

    /// 🔥 AUTO VERIFY (emulator mostly)
    verificationCompleted: (credential) async {
      debugPrint("✅ Auto verification completed");

      await FirebaseAuth.instance
          .signInWithCredential(credential);
    },

    /// ❌ ERROR
    verificationFailed: (e) {
      debugPrint("❌ Verification Failed: ${e.message}");

      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "Auth Error"),
        ),
      );
    },

    /// 📩 OTP SENT
    codeSent: (verificationId, resendToken) {
      debugPrint("📩 OTP Sent");
      debugPrint("🆔 Verification ID: $verificationId");

      setState(() => loading = false);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              OtpScreen(verificationId),
        ),
      );
    },

    /// ⏱ TIMEOUT
    codeAutoRetrievalTimeout: (verificationId) {
      debugPrint("⏱ Auto retrieval timeout");
    },
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [

          /// 🔵 TOP GRADIENT HEADER
          Container(
            height: 260,
            width: double.infinity,
            padding: EdgeInsets.only(top: 60, left: 25, right: 25),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1E88E5),
                  Color(0xFF42A5F5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(35),
                bottomRight: Radius.circular(35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// LOGO / ICON
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.local_hospital,
                    color: Color(0xFF1E88E5),
                    size: 30,
                  ),
                ),

                SizedBox(height: 20),

                Text(
                  "Healthcare Services",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  "Login to continue",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          /// 🔽 FORM SECTION
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  SizedBox(height: 10),

                  Text(
                    "Phone Number",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),

                  SizedBox(height: 8),

                  /// 📱 PREMIUM PHONE INPUT
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 3,
                        )
                      ],
                    ),
                    child: Row(
                      children: [
                        Text(
                          "+91",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: "Enter mobile number",
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 30),

                  /// 🚀 SEND OTP BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: loading ? null : sendOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF1E88E5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: loading
                          ? SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              "Send OTP",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  Spacer(),

                  /// 🔒 TERMS
                  Center(
                    child: Text(
                      "By continuing, you agree to our Terms & Privacy Policy",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                  SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}