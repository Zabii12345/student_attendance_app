import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveRequestModel {
  final String id;
  final String studentId;
  final String startDate;
  final String endDate;
  final String reason;
  final String status;
  final String adminComment;
  final DateTime timestamp;

  LeaveRequestModel({
    required this.id,
    required this.studentId,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    required this.adminComment,
    required this.timestamp,
  });

  factory LeaveRequestModel.fromMap(String id, Map<String, dynamic> data) {
    return LeaveRequestModel(
      id: id,
      studentId: data['studentId'] ?? '',
      startDate: data['startDate'] ?? '',
      endDate: data['endDate'] ?? '',
      reason: data['reason'] ?? '',
      status: data['status'] ?? 'Pending',
      adminComment: data['adminComment'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'startDate': startDate,
      'endDate': endDate,
      'reason': reason,
      'status': status,
      'adminComment': adminComment,
      'timestamp': timestamp,
    };
  }
}