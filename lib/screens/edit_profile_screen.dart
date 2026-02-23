import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> existingData;

  const EditProfileScreen({
    super.key,
    required this.existingData,
  });

  @override
  State<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState
    extends State<EditProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;

  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final addressCtrl = TextEditingController();

  File? imageFile;
  bool saving = false;

  @override
  void initState() {
    super.initState();

    nameCtrl.text =
        widget.existingData["name"] ?? "";
    emailCtrl.text =
        widget.existingData["email"] ?? "";
    addressCtrl.text =
        widget.existingData["address"] ?? "";
  }

  /// ================= IMAGE PICK =================

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  /// ================= IMAGE UPLOAD =================

  Future<String?> uploadImage() async {
    if (imageFile == null) return null;

    final ref = FirebaseStorage.instance
        .ref("profilePhotos/${user!.uid}.jpg");

    await ref.putFile(imageFile!);

    return await ref.getDownloadURL();
  }

  /// ================= SAVE PROFILE =================

  Future<void> saveProfile() async {
    setState(() => saving = true);

    String? photoUrl =
        widget.existingData["photoUrl"];

    if (imageFile != null) {
      photoUrl = await uploadImage();
    }

    await FirebaseFirestore.instance
        .collection("customers")
        .doc(user!.uid)
        .set({
      "name": nameCtrl.text.trim(),
      "email": emailCtrl.text.trim(),
      "address": addressCtrl.text.trim(),
      "phone": user!.phoneNumber,
      "photoUrl": photoUrl,
      "updatedAt":
          FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    setState(() => saving = false);

    Navigator.pop(context);
  }

  /// ================= UI =================

  @override
  Widget build(BuildContext context) {
    final existingPhoto =
        widget.existingData["photoUrl"];

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FF),

      body: ListView(
        children: [

          /// ================= HEADER =================
          Container(
            height: 180,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1E88E5),
                  Color(0xFF42A5F5),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [

                /// BACK BUTTON
                Positioned(
                  left: 10,
                  top: 40,
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                    ),
                    onPressed: () =>
                        Navigator.pop(context),
                  ),
                ),

                /// TITLE
                const Positioned(
                  top: 50,
                  child: Text(
                    "Edit Profile",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),

                /// PROFILE PHOTO
                Positioned(
                  bottom: -40,
                  child: GestureDetector(
                    onTap: pickImage,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor:
                              Colors.white,
                          backgroundImage:
                              imageFile != null
                                  ? FileImage(
                                      imageFile!)
                                  : (existingPhoto !=
                                          null
                                      ? NetworkImage(
                                          existingPhoto)
                                      : null)
                                      as ImageProvider?,
                          child: imageFile ==
                                      null &&
                                  existingPhoto ==
                                      null
                              ? const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Color(
                                      0xFF1E88E5),
                                )
                              : null,
                        ),

                        /// CAMERA ICON
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding:
                                const EdgeInsets
                                    .all(6),
                            decoration:
                                const BoxDecoration(
                              color: Color(
                                  0xFF1E88E5),
                              shape:
                                  BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 60),

          /// ================= FORM CARD =================
          formCard(
            children: [

              premiumField(
                controller: nameCtrl,
                label: "Full Name",
                icon: Icons.person_outline,
              ),

              const SizedBox(height: 16),

              premiumField(
                controller: emailCtrl,
                label: "Email",
                icon: Icons.email_outlined,
              ),

              const SizedBox(height: 16),

              premiumField(
                controller: addressCtrl,
                label: "Address",
                icon:
                    Icons.location_on_outlined,
                maxLines: 2,
              ),
            ],
          ),

          const SizedBox(height: 30),

          /// ================= SAVE BUTTON =================
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 18),
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed:
                    saving ? null : saveProfile,
                style: ElevatedButton
                    .styleFrom(
                  backgroundColor:
                      const Color(
                          0xFF1E88E5),
                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius
                            .circular(16),
                  ),
                ),
                child: saving
                    ? const CircularProgressIndicator(
                        color:
                            Colors.white,
                      )
                    : const Text(
                        "Save Changes",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
              ),
            ),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  /// ================= FORM CARD =================

  Widget formCard(
      {required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(0.05),
            blurRadius: 14,
          )
        ],
      ),
      child: Column(children: children),
    );
  }

  /// ================= PREMIUM FIELD =================

  Widget premiumField({
    required TextEditingController
        controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor:
            const Color(0xFFF4F7FF),
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}