import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:student_attendance_system/services/firebase_service.dart';
import 'package:student_attendance_system/utils/snackbars.dart';
import 'package:student_attendance_system/widgets/custom_button.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  bool isLoading = false;
  bool isAttendanceMarkedToday = false;

  @override
  void initState() {
    super.initState();
    _checkAttendanceStatus();
  }

  Future<void> _checkAttendanceStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final isMarked = await _firebaseService.hasMarkedAttendanceToday(user.uid, today);
      setState(() {
        isAttendanceMarkedToday = isMarked;
      });
    }
  }

  Future<void> _markAttendance() async {
    setState(() => isLoading = true);
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      await _firebaseService.addAttendance(studentId: uid, status: 'Present');
      setState(() {
        isAttendanceMarkedToday = true;
      });
      SnackBarUtils.showSuccess(context, 'Attendance marked successfully!');
    } catch (e) {
      SnackBarUtils.showError(context, 'Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.green,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isAttendanceMarkedToday ? 'Attendance Already Marked!' : 'Mark Your Attendance',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isAttendanceMarkedToday ? 'Attendance Marked' : 'Mark Attendance',
              onPressed: isAttendanceMarkedToday || isLoading ? () async {} : _markAttendance,
            ),
            if (isAttendanceMarkedToday)
              const Padding(
                padding: EdgeInsets.only(top: 10.0),
                child: Text(
                  'Today, you are present!',
                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
  }
}