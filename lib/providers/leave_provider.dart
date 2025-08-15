import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/models/leave_request_model.dart';
import 'package:student_attendance_system/services/firebase_service.dart';

class LeaveProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  List<LeaveRequestModel> _leaveRequests = [];

  LeaveProvider(String studentId) {
    _firebaseService.getLeaveRequests(studentId).listen((snapshot) {
      _leaveRequests = snapshot.docs
          .map((doc) => LeaveRequestModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
      notifyListeners();
    });
  }

  List<LeaveRequestModel> get leaveRequests => _leaveRequests;

  Future<void> requestLeave(String studentId, String startDate, String endDate, String reason) async {
    try {
      await _firebaseService.requestLeave(
        studentId: studentId,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      );
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateLeaveStatus(String leaveId, String status, String? adminComment) async {
    try {
      await _firebaseService.updateLeaveStatus(
        leaveId: leaveId,
        status: status,
        adminComment: adminComment,
      );
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}