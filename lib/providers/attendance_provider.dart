import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/models/attendance_model.dart';
import 'package:student_attendance_system/services/firebase_service.dart';

class AttendanceProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  List<AttendanceModel> _attendanceRecords = [];
  double _attendancePercentage = 0.0;

  AttendanceProvider(String studentId) {
    _firebaseService.getAttendanceHistory(studentId).listen((snapshot) {
      _attendanceRecords = snapshot.docs
          .map((doc) => AttendanceModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
      _updateAttendancePercentage(studentId);
      notifyListeners();
    });
  }

  List<AttendanceModel> get attendanceRecords => _attendanceRecords;
  double get attendancePercentage => _attendancePercentage;

  Future<void> _updateAttendancePercentage(String studentId) async {
    _attendancePercentage = await _firebaseService.getAttendancePercentage(studentId);
    notifyListeners();
  }

  Future<void> markAttendance(String studentId, String status) async {
    try {
      await _firebaseService.addAttendance(studentId: studentId, status: status);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}