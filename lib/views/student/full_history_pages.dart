import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:student_attendance_system/services/firebase_service.dart';

class FullAttendanceHistoryPage extends StatelessWidget {
  const FullAttendanceHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();
    final String? uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return Scaffold(
        appBar: AppBar(
            title: Text('Attendance History', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),),
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: Colors.green,
          centerTitle: true,),
        body: Center(child: Text('User not logged in.')),
      );
    }

    return Scaffold(
      appBar:  AppBar(
          title: Text('Attendance History', style: TextStyle(color: Colors.white , fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.green,
        centerTitle: true,),
      body: StreamBuilder<QuerySnapshot>(
        stream: firebaseService.getAttendanceHistory(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No attendance records.'));
          }

          final records = snapshot.data!.docs;
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Table(
                border: TableBorder.all(color: Colors.grey[300]!, borderRadius: BorderRadius.circular(10)),
                columnWidths: const {
                  0: FlexColumnWidth(1.5),
                  1: FlexColumnWidth(1.5),
                  2: FlexColumnWidth(1),
                },
                children: [
                  // Table Header
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey[200]),
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('Day', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  // Table Rows
                  ...records.map((record) {
                    final data = record.data() as Map<String, dynamic>;
                    final date = DateTime.parse(data['date']);
                    final day = DateFormat('EEEE').format(date);
                    final status = data['status'];
                    final statusColor = status == 'Present' ? Colors.green : Colors.red;
                    return TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(DateFormat('yyyy-MM-dd').format(date)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(day),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class FullLeaveHistoryPage extends StatelessWidget {
  const FullLeaveHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();
    final String? uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return  Scaffold(
        appBar: AppBar(
            title: Text('Leave History', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: Colors.green,
          centerTitle: true,),
        body: Center(child: Text('User not logged in.')),
      );
    }

    return Scaffold(
      appBar:  AppBar(
          title: Text('Leave History', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firebaseService.getLeaveRequests(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No leave requests.'));
          }
          final requests = snapshot.data!.docs;
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Table(
                border: TableBorder.all(color: Colors.grey[300]!, borderRadius: BorderRadius.circular(10)),
                columnWidths: const {
                  0: FlexColumnWidth(1.25),
                  1: FlexColumnWidth(1.25),
                  2: FlexColumnWidth(1.4),
                  3: FlexColumnWidth(1.1),
                },
                children: [
                  // Table Header
                  TableRow(
                    decoration: BoxDecoration(color: Colors.grey[200]),
                    children: const [
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('From', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('To', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('Reason', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  // Table Rows
                  ...requests.map((request) {
                    final data = request.data() as Map<String, dynamic>;
                    final status = data['status'];
                    final statusColor = _getLeaveStatusColor(status);
                    return TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(data['startDate']),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(data['endDate']),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(data['reason']),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getLeaveStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}

