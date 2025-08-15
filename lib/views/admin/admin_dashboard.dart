import 'package:flutter/material.dart';
import 'package:student_attendance_system/services/auth_service.dart';
import 'package:student_attendance_system/views/admin/attendance_records_screen.dart';
import 'package:student_attendance_system/views/admin/leave_approval_screen.dart';
import 'package:student_attendance_system/views/admin/manage_students_screen.dart';
import 'package:student_attendance_system/views/auth/login_screen.dart';
import 'package:student_attendance_system/views/common/reports_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthService authService = AuthService();

    void handleMenuSelection(String value) async {
      if (value == 'signout') {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(child: CircularProgressIndicator()),
        );
        try {
          await authService.signout();
          Navigator.pop(context);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logout successfully'), backgroundColor: Colors.green),
          );
        } catch (e) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Logout failed: $e'), backgroundColor: Colors.redAccent),
          );
        }
      }
    }

    final List<Map<String, dynamic>> actions = [
      {
        'title': 'Manage Students',
        'icon': Icons.group,
        'color': Colors.blue,
        'route': const ManageStudentsScreen(),
      },
      {
        'title': 'View Attendance Records',
        'icon': Icons.calendar_today,
        'color': Colors.orange,
        'route': const AttendanceRecordsScreen(),
      },
      {
        'title': 'Approve Leave Requests',
        'icon': Icons.approval,
        'color': Colors.purple,
        'route': const LeaveApprovalScreen(),
      },
      {
        'title': 'View Reports',
        'icon': Icons.bar_chart,
        'color': Colors.teal,
        'route': const ReportsScreen(),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.green,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton<String>(
            onSelected: handleMenuSelection,
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'signout',
                child: Row(
                  children: [
                    Icon(Icons.logout_outlined, color: Colors.black),
                    SizedBox(width: 10),
                    Text("Logout"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Admin Actions',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: actions.length,
                itemBuilder: (context, index) {
                  final action = actions[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => action['route']),
                      );
                    },
                    child: Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Colors.green, width: 2),
                      ),
                      color: Colors.white,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            action['icon'],
                            size: 48,
                            color: action['color'],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            action['title'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ],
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
  }
}