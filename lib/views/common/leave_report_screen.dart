
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/services/firebase_service.dart';
import 'package:student_attendance_system/utils/snackbars.dart';
import 'package:student_attendance_system/widgets/custom_button.dart';
import 'package:student_attendance_system/widgets/custom_textfield.dart';

class LeaveReportScreen extends StatelessWidget {
  final bool isAdmin;
  final String uid;

  const LeaveReportScreen({
    super.key,
    required this.isAdmin,
    required this.uid,
  });

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();
    final double fontScale = MediaQuery.of(context).size.width < 600 ? 0.9 : 1.0;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Leave Report',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 22.0 * fontScale,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 4.0,
      ),
      body: isAdmin
          ? _buildAdminLeaveView(context, firebaseService, fontScale, screenWidth, screenHeight)
          : _buildUserLeaveView(context, firebaseService, uid, fontScale, screenWidth),
    );
  }

  Widget _buildUserLeaveView(
      BuildContext context,
      FirebaseService firebaseService,
      String uid,
      double fontScale,
      double screenWidth,
      ) {
    return StreamBuilder<QuerySnapshot>(
      stream: firebaseService.getLeaveRequests(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.green));
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.red),
            ),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              'No leave requests.',
              style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.grey[600]),
            ),
          );
        }
        final requests = snapshot.data!.docs;
        return ListView.builder(
          padding: EdgeInsets.all(16.0 * fontScale),
          itemCount: requests.length,
          itemBuilder: (context, index) {
            final data = requests[index].data() as Map<String, dynamic>;
            final status = data['status'];
            final statusColor = _getLeaveStatusColor(status);
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.green,width: 2)
              ),
              margin: EdgeInsets.symmetric(vertical: 8.0 * fontScale, horizontal: 4.0),
              child: ListTile(
                contentPadding: EdgeInsets.all(12.0 * fontScale),
                title: Text(
                  'From: ${data['startDate']} to ${data['endDate']}',
                  style: TextStyle(fontSize: 14.0 * fontScale),
                ),
                subtitle: Text(
                  'Reason: ${data['reason']}\nAdmin Comment: ${data['adminComment'] ?? 'None'}',
                  style: TextStyle(fontSize: 12.0 * fontScale),
                ),
                trailing: Text(
                  status,
                  style: TextStyle(color: statusColor, fontSize: 14.0 * fontScale),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAdminLeaveView(
      BuildContext context,
      FirebaseService firebaseService,
      double fontScale,
      double screenWidth,
      double screenHeight,
      ) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('leaveRequests').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.green));
        }
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.red),
            ),
          );
        }
        final requests = snapshot.data!.docs;
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: Future.wait(requests.map((request) async {
            final data = request.data() as Map<String, dynamic>;
            final userName = await firebaseService.getUserName(data['studentId']);
            return {
              'id': request.id,
              'studentId': data['studentId'],
              'name': userName,
              'startDate': data['startDate'],
              'endDate': data['endDate'],
              'reason': data['reason'],
              'status': data['status'],
              'adminComment': data['adminComment'] ?? 'None',
            };
          })),
          builder: (context, leaveSnapshot) {
            if (leaveSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.green));
            }
            if (leaveSnapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${leaveSnapshot.error}',
                  style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.red),
                ),
              );
            }
            final leaveData = leaveSnapshot.data ?? [];
            return SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                  clipBehavior: Clip.none,
                  child: DataTable(
                    border: TableBorder.all(
                      color: Colors.green,
                      width: 2.0,
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    headingRowColor: WidgetStatePropertyAll(Colors.grey[200]),
                    columnSpacing: screenWidth < 600 ? 10.0 : 20.0,
                    columns: [
                      DataColumn(
                        label: Text(
                          'Name',
                          style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Date',
                          style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Reason',
                          style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Status',
                          style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Actions',
                          style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                    rows: leaveData.map((request) {
                      return DataRow(cells: [
                        DataCell(Text(request['name'], style: TextStyle(fontSize: 14.0 * fontScale))),
                        DataCell(Text('${request['startDate']} to ${request['endDate']}', style: TextStyle(fontSize: 14.0 * fontScale))),
                        DataCell(Text(request['reason'], style: TextStyle(fontSize: 14.0 * fontScale))),
                        DataCell(
                          Text(
                            request['status'],
                            style: TextStyle(
                              fontSize: 14.0 * fontScale,
                              color: _getLeaveStatusColor(request['status']),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        DataCell(
                          Builder(
                            builder: (context) => IconButton(
                              icon: Icon(Icons.edit_square, size: 20.0 * fontScale, color: Colors.blue),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: screenWidth * 0.9, maxHeight: screenHeight * 0.6),
                                    child: EditLeaveDialog(
                                      leaveId: request['id'],
                                      studentId: request['studentId'],
                                      studentName: request['name'],
                                      currentStatus: request['status'],
                                      firebaseService: firebaseService,
                                      fontScale: fontScale,
                                    ),
                                  ),
                                );
                              },
                              tooltip: 'Edit Leave',
                            ),
                          ),
                        ),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getLeaveStatusColor(String status) {
    switch (status) {
      case 'Approved':
      case 'Present':
        return Colors.green;
      case 'Rejected':
      case 'Absent':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}

class EditLeaveDialog extends StatefulWidget {
  final String leaveId;
  final String studentId;
  final String studentName;
  final String currentStatus;
  final FirebaseService firebaseService;
  final double fontScale;

  const EditLeaveDialog({
    super.key,
    required this.leaveId,
    required this.studentId,
    required this.studentName,
    required this.currentStatus,
    required this.firebaseService,
    required this.fontScale,
  });

  @override
  State<EditLeaveDialog> createState() => _EditLeaveDialogState();
}

class _EditLeaveDialogState extends State<EditLeaveDialog> {
  final TextEditingController _commentController = TextEditingController();
  String? selectedStatus;
  final List<String> statuses = ['Approved', 'Rejected', 'Pending'];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: BorderSide(color: Colors.green[200]!, width: 1.5),
      ),
      backgroundColor: Colors.green[50],
      elevation: 4.0,
      title: Text(
        'Edit Leave for ${widget.studentName}',
        style: TextStyle(
          fontSize: 18.0 * widget.fontScale,
          fontWeight: FontWeight.bold,
          color: Colors.green[900],
        ),
        textAlign: TextAlign.center,
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenWidth * 0.9,
          maxHeight: screenHeight * 0.6,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.0 * widget.fontScale),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8.0 * widget.fontScale),
                  border: Border.all(color: Colors.green[700]!, width: 1.5),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    hint: Text(
                      'Select Status',
                      style: TextStyle(
                        fontSize: 14.0 * widget.fontScale,
                        color: Colors.grey[600],
                      ),
                    ),
                    value: selectedStatus ?? widget.currentStatus,
                    isExpanded: true,
                    icon: Icon(
                      Icons.arrow_drop_down,
                      color: Colors.green[700],
                      size: 24.0 * widget.fontScale,
                    ),
                    items: statuses.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Row(
                          children: [
                            Icon(
                              status == 'Approved'
                                  ? Icons.check_circle
                                  : status == 'Rejected'
                                  ? Icons.cancel
                                  : Icons.hourglass_empty,
                              color: _getLeaveStatusColor(status),
                              size: 18.0 * widget.fontScale,
                            ),
                            SizedBox(width: 8.0 * widget.fontScale),
                            Text(
                              status,
                              style: TextStyle(
                                fontSize: 14.0 * widget.fontScale,
                                color: Colors.grey[800],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedStatus = value;
                      });
                    },
                  ),
                ),
              ),
              SizedBox(height: 12.0 * widget.fontScale),
              CustomTextField(
                controller: _commentController,
                hintText: 'Enter comment (optional)',
                labeltext: 'Admin Comment',
                prefixicon: Icon(Icons.comment, color: Colors.green[700]),
                isPassword: false,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            foregroundColor: Colors.grey[600],
            side: BorderSide(color: Colors.grey[400]!, width: 1.0),
            padding: EdgeInsets.symmetric(horizontal: 16.0 * widget.fontScale, vertical: 8.0 * widget.fontScale),
          ),
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(
              fontSize: 14.0 * widget.fontScale,
              color: Colors.grey[600],
            ),
          ),
        ),
        CustomButton(
          text: 'Save',
          onPressed: () async {
            if (selectedStatus == null) {
              SnackBarUtils.showError(context, 'Please select status');
              return;
            }
            try {
              await widget.firebaseService.updateLeaveStatus(
                leaveId: widget.leaveId,
                status: selectedStatus!,
                adminComment: _commentController.text.trim(),
              );
              SnackBarUtils.showSuccess(context, 'Leave status updated');
              Navigator.pop(context);
            } catch (e) {
              SnackBarUtils.showError(context, 'Error: $e');
            }
          },
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 14.0 * widget.fontScale,
        ),
      ],
      actionsPadding: EdgeInsets.symmetric(horizontal: 16.0 * widget.fontScale, vertical: 8.0 * widget.fontScale),
    );
  }

  Color _getLeaveStatusColor(String status) {
    switch (status) {
      case 'Approved':
      case 'Present':
        return Colors.green;
      case 'Rejected':
      case 'Absent':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}
