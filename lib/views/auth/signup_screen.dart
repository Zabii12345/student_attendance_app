import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/services/auth_service.dart';
import 'package:student_attendance_system/utils/validators.dart';
import 'package:student_attendance_system/views/auth/login_screen.dart';
import 'package:student_attendance_system/widgets/custom_button.dart';
import 'package:student_attendance_system/widgets/custom_textfield.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();
  final AuthService authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  String selectedRole = 'user'; // Default role

  Future<void> signup() async {
    try {
      final user = await authService.signup(
        emailController.text.trim(),
        passwordController.text.trim(),
        nameController.text.trim(),
          selectedRole
      );

      if (user != null) {
        print("Signup successful");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("User registration successful"),
            backgroundColor: Colors.green,
          ),
        );
        await Future.delayed(const Duration(milliseconds: 300));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Registration Failed: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Welcome",
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 40),
                  CustomTextField(
                    controller: nameController,
                    hintText: 'Enter your name',
                    labeltext: 'Full Name',
                    prefixicon: const Icon(Icons.person_outline_rounded),
                    validator: (value) => Validators.validateName(value),
                  ),
                  const SizedBox(height: 30),
                  CustomTextField(
                    controller: emailController,
                    hintText: 'Enter your email',
                    labeltext: 'Email',
                    prefixicon: const Icon(Icons.email_outlined),
                    validator: (value) => Validators.validateEmail(value),
                  ),
                  const SizedBox(height: 30),
                  CustomTextField(
                    controller: passwordController,
                    hintText: 'Enter password',
                    isPassword: true,
                    labeltext: 'Password',
                    prefixicon: const Icon(Icons.lock_outline),
                    validator: (value) => Validators.validatePassword(value),
                  ),
                  const SizedBox(height: 30),
                  CustomTextField(
                    controller: confirmPassController,
                    hintText: 'Enter password again',
                    isPassword: true,
                    labeltext: 'Confirm Password',
                    prefixicon: const Icon(Icons.lock_outline),
                    validator: (value) => Validators.validateConfirmPassword(value, passwordController.text),
                  ),
                  const SizedBox(height: 30),

                  CustomButton(
                    text: "Register",
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        await signup();
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                      );
                    },
                    child: const Text(
                      "Already have an account? Login",
                      style: TextStyle(color: CupertinoColors.activeBlue, fontSize: 15),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}