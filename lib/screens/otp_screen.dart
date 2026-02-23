import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'main_nav_screen.dart';

class OtpScreen extends StatefulWidget {
  final String verificationId;

  const OtpScreen(this.verificationId, {super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final otpController = TextEditingController();
  bool loading = false;
  int resendSeconds = 30;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;

      if (resendSeconds > 0) {
        setState(() => resendSeconds--);
        startTimer();
      }
    });
  }

  /* ================= VERIFY OTP ================= */

  void verifyOtp() async {
    final smsCode = otpController.text.trim();

    if (smsCode.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid OTP")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: widget.verificationId,
        smsCode: smsCode,
      );

      final userCred = await FirebaseAuth.instance
          .signInWithCredential(credential);

      final user = userCred.user!;

      /// Create profile
      final doc = FirebaseFirestore.instance
          .collection("customers")
          .doc(user.uid);

      if (!(await doc.get()).exists) {
        await doc.set({
          "uid": user.uid,
          "phone": user.phoneNumber,
          "createdAt": FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const MainNavScreen(),
        ),
        (_) => false,
      );
    }

    on FirebaseAuthException catch (e) {
      String msg = "Invalid OTP";

      if (e.code == "session-expired") {
        msg = "OTP expired. Resend again.";
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(msg)));
    }

    catch (e) {
      debugPrint("OTP ERROR → $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Verification failed")),
      );
    }

    if (mounted) setState(() => loading = false);
  }

  /* ================= UI ================= */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              /// HEADER
              Container(
                height: 240,
                width: double.infinity,
                padding: const EdgeInsets.only(
                    top: 60, left: 25, right: 25),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1E88E5),
                      Color(0xFF42A5F5),
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(35),
                    bottomRight: Radius.circular(35),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.lock,
                          color: Color(0xFF1E88E5)),
                    ),

                    SizedBox(height: 18),

                    Text(
                      "OTP Verification",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 6),

                    Text(
                      "Enter the 6-digit code sent to your phone",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              /// FORM
              Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  children: [

                    const SizedBox(height: 20),

                    /// OTP BOX
                    TextField(
                      controller: otpController,
                      keyboardType:
                          TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 6,
                      style: const TextStyle(
                        fontSize: 22,
                        letterSpacing: 8,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        counterText: "",
                        hintText: "------",
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(
                                  Radius.circular(15)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    /// VERIFY BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        onPressed:
                            loading ? null : verifyOtp,
                        child: loading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text(
                                "Verify & Continue"),
                      ),
                    ),

                    const SizedBox(height: 25),

                    resendSeconds > 0
                        ? Text(
                            "Resend OTP in $resendSeconds sec")
                        : TextButton(
                            onPressed: () {},
                            child:
                                const Text("Resend OTP"),
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}