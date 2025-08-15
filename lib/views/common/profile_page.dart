import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:student_attendance_system/services/firebase_service.dart';
import 'package:student_attendance_system/widgets/custom_button.dart';
import 'package:student_attendance_system/widgets/custom_textfield.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  TextEditingController namecontroller = TextEditingController();
  TextEditingController emailcontroller = TextEditingController();
  TextEditingController phonecontroller = TextEditingController();
  String countryCode = '+92';
  String? photourl;
  File? imageFile;

  @override
  void initState() {
    super.initState();
    fetchuserdata();
  }

  Future<void> fetchuserdata() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection(
          'users').doc(user.uid).get();
      if (doc.exists) {
        namecontroller.text = doc['name'] ?? '';
        emailcontroller.text = doc['email'] ?? user.email ?? '';
        String? fullPhone = doc['phone'];
        if (fullPhone != null) {
          if (fullPhone.startsWith('+91')) {
            countryCode = '+91';
          } else if (fullPhone.startsWith('+92')) {
            countryCode = '+92';
          }
          // Check if fullPhone is long enough before substring
          phonecontroller.text = fullPhone.length > 3 ? fullPhone.substring(3) : fullPhone;
        }
        photourl = doc['photoUrl'];
      }
      setState(() {});
    }
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> saveData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Validation: Check if all fields are filled
    if (namecontroller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty.'), backgroundColor: Colors.redAccent,),
      );
      return;
    }

    if (emailcontroller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email cannot be empty.'), backgroundColor: Colors.redAccent,),
      );
      return;
    }

    if (phonecontroller.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phone number cannot be empty.'), backgroundColor: Colors.redAccent,),
      );
      return;
    }

    if (imageFile == null && photourl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture is required.'), backgroundColor: Colors.redAccent,),
      );
      return;
    }

    String? newPhotoUrl = photourl;
    if (imageFile != null) {
      newPhotoUrl = await FirebaseService().uploadProfilePicture(user.uid, imageFile!);
      if (newPhotoUrl == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to upload profile picture. Please try again.'), backgroundColor: Colors.redAccent,),
        );
        return;
      }
    }

    final String phoneText = phonecontroller.text.trim();
    String? fullPhone;
    if (phoneText.isNotEmpty) {
      if (phoneText.length != 10 || !RegExp(r'^\d{10}$').hasMatch(phoneText)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Phone number must be exactly 10 digits.'), backgroundColor: Colors.redAccent,),
        );
        return;
      }
      fullPhone = '$countryCode$phoneText';
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Phone number cannot be empty.'), backgroundColor: Colors.redAccent,),
      );
      return;
    }

    final Map<String, dynamic> data = {
      'name': namecontroller.text.trim(),
      'email': emailcontroller.text.trim(),
      'photoUrl': newPhotoUrl,
      'phone': fullPhone,
    };

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(data, SetOptions(merge: true));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green,),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile: $e'), backgroundColor: Colors.redAccent,),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Complete Profile", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20,),
                GestureDetector(
                  onTap: pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage: imageFile != null
                        ? FileImage(imageFile!) as ImageProvider
                        : (photourl != null ? NetworkImage(photourl!) : null) as ImageProvider?,
                    child: imageFile == null && photourl == null ?
                    const Icon(Icons.person, size: 50,) : null,
                  ),
                ),
                const SizedBox(height: 30,),
                CustomTextField(
                    controller: namecontroller,
                    hintText: "Enter your name",
                    labeltext: "Name",
                    prefixicon: const Icon(Icons.person_outline)),
                const SizedBox(height: 20,),
                CustomTextField(
                    controller: emailcontroller,
                    hintText: "Enter your email",
                    labeltext: "Email",
                    prefixicon: const Icon(Icons.email_outlined)),
                const SizedBox(height: 30,),
                CustomTextField(
                  controller: phonecontroller,
                  hintText: "Phone Number (10 digits)",
                  labeltext: "Phone",
                  prefixicon: DropdownButton<String>(
                    value: countryCode,
                    items: const [
                      DropdownMenuItem(value: '+91', child: Padding(
                        padding: EdgeInsets.only( left: 15.0),
                        child: Text('+91 🇮🇳'),
                      )),
                      DropdownMenuItem(value: '+92', child: Padding(
                        padding: EdgeInsets.only( left: 15.0),
                        child: Text('+92 🇵🇰'),
                      )),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          countryCode = value;
                        });
                      }
                    },
                    underline: const SizedBox(), // Remove default underline
                    icon: const Icon(Icons.arrow_drop_down, size: 20), // Compact dropdown icon
                    style: const TextStyle(fontSize: 14, color: Colors.black), // Match text field style
                  ),
                  keyboardType: TextInputType.phone,// Enforce 10 digits
                ),

                const SizedBox(height: 30,),
                CustomButton(text: "Save Data",
                    onPressed: () async {
                      await saveData();
                    })
              ],
            ),
          ),
        ),
      ),
    );
  }
  @override
  void dispose() {
    namecontroller.dispose();
    emailcontroller.dispose();
    phonecontroller.dispose();
    super.dispose();
  }
}