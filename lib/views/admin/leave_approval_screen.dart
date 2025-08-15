
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/models/leave_request_model.dart';
import 'package:student_attendance_system/services/firebase_service.dart';
import 'package:student_attendance_system/utils/snackbars.dart';
import 'package:student_attendance_system/widgets/custom_button.dart';
import 'package:student_attendance_system/widgets/custom_textfield.dart';

class LeaveApprovalScreen extends StatelessWidget {
  const LeaveApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();
    final double screenWidth = MediaQuery.of(context).size.width;
    final double fontScale = screenWidth < 600 ? 0.9 : 1.0;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Leave Approval',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.green,
          iconTheme: const IconThemeData(color: Colors.white),
          elevation: 4.0,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Approved'),
              Tab(text: 'Rejected'),
            ],
          ),
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: firebaseService.getAllLeaveRequests(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'No leave requests.',
                  style: TextStyle(fontSize: 16.0, color: Colors.grey),
                ),
              );
            }
            final requests = snapshot.data!.docs
                .map((doc) => LeaveRequestModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
                .toList();
            return TabBarView(
              children: [
                _buildLeaveList(context, requests, 'Pending', firebaseService, fontScale),
                _buildLeaveList(context, requests, 'Approved', firebaseService, fontScale),
                _buildLeaveList(context, requests, 'Rejected', firebaseService, fontScale),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLeaveList(
      BuildContext context,
      List<LeaveRequestModel> requests,
      String status,
      FirebaseService firebaseService,
      double fontScale,
      ) {
    final filteredRequests = requests.where((request) => request.status == status).toList();
    if (filteredRequests.isEmpty) {
      return const Center(
        child: Text(
          'No requests in this category.',
          style: TextStyle(fontSize: 16.0, color: Colors.grey),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView.builder(
          padding: EdgeInsets.all(16.0 * fontScale),
          itemCount: filteredRequests.length,
          itemBuilder: (context, index) {
            final request = filteredRequests[index];
            return FutureBuilder<String>(
              future: firebaseService.getUserName(request.studentId),
              builder: (context, nameSnapshot) {
                if (nameSnapshot.connectionState == ConnectionState.waiting) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 2.0 * fontScale),
                    child: Center(
                      child: SizedBox(
                        width: 20.0 * fontScale,
                        height: 20.0 * fontScale,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  );
                }
                final userName = nameSnapshot.data ?? 'Unknown User';
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 8.0 * fontScale),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                    side: BorderSide(
                      color: request.status == 'Pending' ? Colors.orange : request.status == 'Approved' ? Colors.green : Colors.red,
                      width: 2,
                    ),
                  ),
                  color: request.status == 'Pending' ? Colors.orange.shade50 : request.status == 'Approved' ? Colors.green.shade50 : Colors.red.shade50,
                  child: Padding(
                    padding: EdgeInsets.all(16.0 * fontScale),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Name: $userName',
                                style: TextStyle(
                                  fontSize: 16.0 * fontScale,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            Text(
                              request.status,
                              style: TextStyle(
                                fontSize: 14.0 * fontScale,
                                fontWeight: FontWeight.w600,
                                color: _getLeaveStatusColor(request.status),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.0 * fontScale),
                        Text(
                          'From: ${request.startDate} to ${request.endDate}',
                          style: TextStyle(
                            fontSize: 14.0 * fontScale,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 4.0 * fontScale),
                        Text(
                          'Reason: ${request.reason}',
                          style: TextStyle(
                            fontSize: 14.0 * fontScale,
                            color: Colors.black87,
                          ),
                        ),
                        if (request.status == 'Pending') ...[
                          SizedBox(height: 12.0 * fontScale),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Flexible(
                                child: CustomButton(
                                  text: 'Approve',
                                  onPressed: () async {
                                    await showDialog(
                                      context: context,
                                      builder: (context) => ApproveRejectDialog(
                                        leaveId: request.id,
                                        status: 'Approved',
                                        studentId: request.studentId,
                                      ),
                                    );
                                  },
                                  backgroundColor: Colors.green,
                                  textColor: Colors.white,
                                  fontSize: 14.0 * fontScale,
                                ),
                              ),
                              SizedBox(width: 8.0 * fontScale),
                              Flexible(
                                child: CustomButton(
                                  text: 'Reject',
                                  onPressed: () async {
                                    await showDialog(
                                      context: context,
                                      builder: (context) => ApproveRejectDialog(
                                        leaveId: request.id,
                                        status: 'Rejected',
                                        studentId: request.studentId,
                                      ),
                                    );
                                  },
                                  backgroundColor: Colors.red,
                                  textColor: Colors.white,
                                  fontSize: 14.0 * fontScale,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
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

class ApproveRejectDialog extends StatefulWidget {
  final String leaveId;
  final String status;
  final String studentId;

  const ApproveRejectDialog({
    super.key,
    required this.leaveId,
    required this.status,
    required this.studentId,
  });

  @override
  State<ApproveRejectDialog> createState() => _ApproveRejectDialogState();
}

class _ApproveRejectDialogState extends State<ApproveRejectDialog> {
  final TextEditingController _commentController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();

  @override
  Widget build(BuildContext context) {
    final double fontScale = MediaQuery.of(context).size.width < 600 ? 0.9 : 1.0;
    return AlertDialog(
      title: Text(
        '${widget.status} Leave Request',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18.0 * fontScale,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomTextField(
            controller: _commentController,
            hintText: 'Enter comment (optional)',
            labeltext: 'Admin Comment',
            prefixicon: const Icon(Icons.comment),
            isPassword: false,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(fontSize: 14.0 * fontScale),
          ),
        ),
        CustomButton(
          text: widget.status,
          onPressed: () async {
            try {
              await _firebaseService.updateLeaveStatus(
                leaveId: widget.leaveId,
                status: widget.status,
                adminComment: _commentController.text.trim(),
              );
              SnackBarUtils.showSuccess(context, 'Leave ${widget.status.toLowerCase()} successfully!');
              Navigator.pop(context);
            } catch (e) {
              SnackBarUtils.showError(context, 'Error: $e');
            }
          },
          backgroundColor: widget.status == 'Approved' ? Colors.green : Colors.red,
          textColor: Colors.white,
          fontSize: 14.0 * fontScale,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}

extension on FirebaseService {
  Stream<QuerySnapshot> getAllLeaveRequests() {
    return FirebaseFirestore.instance
        .collection('leaveRequests')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<String> getUserName(String studentId) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(studentId).get();
      if (doc.exists) {
        return doc.data()?['name'] ?? 'Unknown User';
      }
      return 'Unknown User';
    } catch (e) {
      return 'Unknown User';
    }
  }
}