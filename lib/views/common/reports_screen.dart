
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/services/firebase_service.dart';

import 'attendance_report_screen.dart';
import 'leave_report_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    final double fontScale = MediaQuery.of(context).size.width < 600 ? 0.9 : 1.0;
    final double screenWidth = MediaQuery.of(context).size.width;

    if (uid == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Reports', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: Colors.green,
          centerTitle: true,
          elevation: 4.0,
        ),
        body: Center(
          child: Text(
            'User not logged in.',
            style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.grey[600]),
          ),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: firebaseService.getUserData(uid),
      builder: (context, userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.green)));
        }
        if (userSnapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Error: ${userSnapshot.error}',
                style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.red),
              ),
            ),
          );
        }
        if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
          return Scaffold(
            body: Center(
              child: Text(
                'User not found',
                style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.grey[600]),
              ),
            ),
          );
        }

        final userData = userSnapshot.data!.data() as Map<String, dynamic>;
        final bool isAdmin = userData['role'] == 'admin';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Reports', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            iconTheme: const IconThemeData(color: Colors.white),
            backgroundColor: Colors.green,
            centerTitle: true,
            elevation: 4.0,
          ),
          body: Padding(
            padding: EdgeInsets.all(16.0 * fontScale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Report',
                  style: TextStyle(
                    fontSize: 24.0 * fontScale,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[900],
                  ),
                ),
                SizedBox(height: 20.0 * fontScale),
                Card(
                  color: Colors.green[50],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    side: BorderSide(color: Colors.green, width: 2),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(16.0 * fontScale),
                    title: Text(
                      'Attendance Report',
                      style: TextStyle(
                        fontSize: 18.0 * fontScale,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[900],
                      ),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, color: Colors.green[700], size: 20.0 * fontScale),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AttendanceReportScreen(
                            isAdmin: isAdmin,
                            uid: uid,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: 16.0 * fontScale),
                Card(
                  color: Colors.green[50],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    side: BorderSide(color: Colors.green, width: 2),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.all(15.0 * fontScale),
                    title: Text(
                      'Leave Report',
                      style: TextStyle(
                        fontSize: 18.0 * fontScale,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[900],
                      ),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, color: Colors.green[700], size: 20.0 * fontScale),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LeaveReportScreen(
                            isAdmin: isAdmin,
                            uid: uid,
                          ),
                        ),
                      );
                    },
                  ),
                ),

              ],
            ),
          ),
        );
      },
    );
  }
}
