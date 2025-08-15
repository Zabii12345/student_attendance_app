import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

import '../models/attendance_model.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get user data stream for the dashboard profile
  Stream<DocumentSnapshot> getUserData(String uid) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  Stream<Map<String, dynamic>> calculateAttendanceStats(String uid) {
    final startDate = DateTime(2025, 8, 6);
    final endDate = DateTime.now();
    final dates = _generateDates(startDate, endDate);

    // Stream for attendance records
    final attendanceStream = _firestore
        .collection('attendance')
        .where('studentId', isEqualTo: uid)
        .snapshots();

    // Stream for approved leave requests
    final leaveStream = _firestore
        .collection('leaveRequests')
        .where('studentId', isEqualTo: uid)
        .where('status', isEqualTo: 'Approved')
        .snapshots();

    // Combine both streams
    return CombineLatestStream.list([attendanceStream, leaveStream]).map((snapshots) {
      final attendanceSnapshot = snapshots[0] as QuerySnapshot;
      final leaveSnapshot = snapshots[1] as QuerySnapshot;

      final attendanceRecords = attendanceSnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
      final approvedLeaves = leaveSnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();

      int presentCount = 0;
      int leaveCount = 0;
      int absentCount = 0;
      final history = <Map<String, dynamic>>[];

      for (final date in dates) {
        final dateStr = DateFormat('yyyy-MM-dd').format(date);
        final attendance = attendanceRecords.firstWhere(
              (record) => record['date'] == dateStr,
          orElse: () => {},
        );
        if (attendance.isNotEmpty) {
          final status = attendance['status'];
          if (status == 'Present') presentCount++;
          else if (status == 'Leave') leaveCount++;
          else absentCount++;
          history.add({'date': dateStr, 'status': status});
        } else {
          final leave = approvedLeaves.firstWhere(
                (leave) => _isDateInLeaveRange(date, leave['startDate'], leave['endDate']),
            orElse: () => {},
          );
          if (leave.isNotEmpty) {
            leaveCount++;
            history.add({'date': dateStr, 'status': 'Leave'});
          } else {
            absentCount++;
            history.add({'date': dateStr, 'status': 'Absent'});
          }
        }
      }

      final totalDays = dates.length;
      final presentPercent = totalDays > 0 ? (presentCount / totalDays) * 100 : 0.0;
      final leavePercent = totalDays > 0 ? (leaveCount / totalDays) * 100 : 0.0;
      final absentPercent = totalDays > 0 ? (absentCount / totalDays) * 100 : 0.0;

      return {
        'presentPercent': presentPercent,
        'leavePercent': leavePercent,
        'absentPercent': absentPercent,
        'history': history,
      };
    });
  }

  Future<String> getUserName(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.exists ? (doc.data()?['name'] ?? 'Unknown' ): 'Unknown';
  }

  Future<void> updateAttendance(String studentId, String date, String status) async {
    await _firestore.collection('attendance').doc('$studentId-$date').set({
      'studentId': studentId,
      'date': date,
      'status': status,
      'timestamp': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }




  /// Upload profile picture to Supabase Storage
  Future<String> uploadProfilePicture(String uid, File file) async {
    try {
      final fileName = 'profilePics/$uid.jpg';
      final response = await _supabase.storage
          .from('profiles') // <-- Change 'avatars' to your bucket name
          .update(fileName, file);

      if (response.isNotEmpty) {
        // Get public URL for the uploaded file
        final publicUrl = _supabase.storage.from('profiles').getPublicUrl(fileName);
        final cacheBusterUrl = '$publicUrl?t=${DateTime.now().millisecondsSinceEpoch}';
        return cacheBusterUrl;
      } else {
        throw Exception("Failed to upload profile picture");
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Add Attendance
  Future<void> addAttendance({
    required String studentId,
    required String status, // Present/Absent/Leave
  }) async {
    String today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final existing = await _firestore
        .collection('attendance')
        .where('studentId', isEqualTo: studentId)
        .where('date', isEqualTo: today)
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception("Attendance already marked for today");
    }

    await _firestore.collection('attendance').add({
      'studentId': studentId,
      'date': today,
      'day': DateFormat('EEEE').format(DateTime.now()),
      'status': status,
      'time': DateTime.now().toIso8601String(),
    });
  }

  Future<bool> hasMarkedAttendanceToday(String studentId, String date) async {
    final existing = await _firestore
        .collection('attendance')
        .where('studentId', isEqualTo: studentId)
        .where('date', isEqualTo: date)
        .limit(1)
        .get();
    return existing.docs.isNotEmpty;
  }


  /// CRUD - Add Student
  Future<void> addStudent(Map<String, dynamic> data) async {
    await _firestore.collection('users').add(data);
  }

  /// CRUD - Update Student
  Future<void> updateStudent(String id, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(id).update(data);
  }

  /// CRUD - Delete Student
  Future<void> deleteStudent(String id) async {
    await _firestore.collection('users').doc(id).delete();
  }

  /// Leave Request
  Future<void> requestLeave({
    required String studentId,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    await _firestore.collection('leaveRequests').add({
      'studentId': studentId,
      'startDate': startDate,
      'endDate': endDate,
      'reason': reason,
      'status': 'Pending',
      'adminComment': '',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Approve/Reject Leave
  Future<void> updateLeaveStatus({
    required String leaveId,
    required String status, // Approved / Rejected
    String? adminComment,
  }) async {
    await _firestore.collection('leaveRequests').doc(leaveId).update({
      'status': status,
      'adminComment': adminComment ?? '',
    });
  }

  /// Get Student Attendance Percentage
  Future<double> getAttendancePercentage(String studentId) async {
    final totalDocs = await _firestore
        .collection('attendance')
        .where('studentId', isEqualTo: studentId)
        .get();
    if (totalDocs.docs.isEmpty) return 0.0;

    final presentDocs =
        totalDocs.docs.where((doc) => doc['status'] == 'Present').length;

    return (presentDocs / totalDocs.docs.length) * 100;
  }

  /// Get user role (admin or student)
  Future<String> getUserRole(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) {
      throw Exception("User not found");
    }
    final data = doc.data();
    if (data == null || !data.containsKey('role')) {
      throw Exception("Role not set for this user");
    }
    return data['role'] as String;
  }

  /// Get attendance history for a student
  Stream<QuerySnapshot> getAttendanceHistory(String studentId) {
    return _firestore
        .collection('attendance')
        .where('studentId', isEqualTo: studentId)
        .orderBy('date', descending: true)
        .snapshots();
  }

  /// Get leave requests for a student
  Stream<QuerySnapshot> getLeaveRequests(String studentId) {
    return _firestore
        .collection('leaveRequests')
        .where('studentId', isEqualTo: studentId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }


  // Future<String> getUserName(String uid) async {
  //   final doc = await _firestore.collection('users').doc(uid).get();
  //   return doc.data()?['name'] ?? 'Unknown';
  // }

  List<DateTime> _generateDates(DateTime start, DateTime end) {
    List<DateTime> dates = [];
    DateTime current = start;
    while (!current.isAfter(end)) {
      if (current.weekday != DateTime.sunday) {
        dates.add(current);
      }
      current = current.add(const Duration(days: 1));
    }
    return dates;
  }

  bool _isDateInLeaveRange(DateTime date, String startDate, String endDate) {
    final start = DateFormat('yyyy-MM-dd').parse(startDate);
    final end = DateFormat('yyyy-MM-dd').parse(endDate);
    return date.isAfter(start.subtract(const Duration(days: 1))) && date.isBefore(end.add(const Duration(days: 1)));
  }


  // Future<void> updateAttendance(String studentId, String date, String status) async {
  //   await _firestore.collection('attendance').doc('$studentId-$date').set({
  //     'studentId': studentId,
  //     'date': date,
  //     'status': status,
  //     'timestamp': FieldValue.serverTimestamp(),
  //   }, SetOptions(merge: true));
  // }

  Stream<QuerySnapshot> getAllAttendanceRecords() {
    return _firestore
        .collection('attendance')
        .orderBy('date', descending: true)
        .snapshots();
  }

  Future<List<Map<String, dynamic>>> getStudentNames(List<AttendanceModel> records) async {
    final studentIds = records.map((record) => record.studentId).toSet().toList();
    final List<Map<String, dynamic>> studentNames = [];
    for (final studentId in studentIds) {
      try {
        final doc = await _firestore.collection('users').doc(studentId).get();
        if (doc.exists) {
          studentNames.add({
            'studentId': studentId,
            'name': doc.data()?['name'] ?? 'N/A',
          });
        } else {
          studentNames.add({'studentId': studentId, 'name': 'N/A'});
        }
      } catch (e) {
        print('Error fetching student name for $studentId: $e'); // Debug log
        studentNames.add({'studentId': studentId, 'name': 'N/A'});
      }
    }
    return studentNames;
  }

  Future<List<Map<String, dynamic>>> getStudentsNames(List<AttendanceModel> records) async {
    final List<Map<String, dynamic>> studentNames = [];
    for (final record in records) {
      try {
        final doc = await _firestore.collection('users').doc(record.studentId).get();
        studentNames.add({
          'studentId': record.studentId,
          'name': doc.exists ? (doc.data()?['name'] ?? 'N/A') : 'N/A',
        });
      } catch (e) {
        print('Error fetching student name for ${record.studentId}: $e');
        studentNames.add({'studentId': record.studentId, 'name': 'N/A'});
      }
    }
    return studentNames;
  }
   }