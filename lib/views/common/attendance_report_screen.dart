
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';
import 'package:student_attendance_system/services/firebase_service.dart';
import 'package:student_attendance_system/utils/snackbars.dart';
import 'package:student_attendance_system/widgets/custom_button.dart';

class AttendanceReportScreen extends StatelessWidget {
  final bool isAdmin;
  final String uid;

  const AttendanceReportScreen({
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
          'Attendance Report',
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
          ? _buildAdminAttendanceView(context, firebaseService, fontScale, screenWidth, screenHeight)
          : _buildUserAttendanceView(context, firebaseService, uid, fontScale, screenWidth, screenHeight),
    );
  }

  Widget _buildUserAttendanceView(
      BuildContext context,
      FirebaseService firebaseService,
      String uid,
      double fontScale,
      double screenWidth,
      double screenHeight,
      ) {
    return StreamBuilder<Map<String, dynamic>>(
      stream: firebaseService.calculateAttendanceStats(uid),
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
        final stats = snapshot.data ?? {'presentPercent': 0.0, 'leavePercent': 0.0, 'absentPercent': 0.0, 'history': []};
        final history = stats['history'] as List<Map<String, dynamic>>;

        return LayoutBuilder(
          builder: (context, constraints) {
            final chartHeight = screenWidth < 400 ? screenHeight * 0.25 : screenHeight * 0.3;
            return SingleChildScrollView(
              padding: EdgeInsets.all(16.0 * fontScale),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attendance Statistics',
                    style: TextStyle(fontSize: 18.0 * fontScale, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20.0 * fontScale),
                  SizedBox(
                    height: chartHeight,
                    width: constraints.maxWidth,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            value: stats['presentPercent'],
                            color: Colors.green,
                            title: '${stats['presentPercent'].toStringAsFixed(1)}%',
                            radius: screenWidth < 400 ? 60 : 80,
                            titleStyle: TextStyle(fontSize: 14.0 * fontScale, color: Colors.white),
                          ),
                          PieChartSectionData(
                            value: stats['leavePercent'],
                            color: Colors.orange,
                            title: '${stats['leavePercent'].toStringAsFixed(1)}%',
                            radius: screenWidth < 400 ? 60 : 80,
                            titleStyle: TextStyle(fontSize: 14.0 * fontScale, color: Colors.white),
                          ),
                          PieChartSectionData(
                            value: stats['absentPercent'],
                            color: Colors.red,
                            title: '${stats['absentPercent'].toStringAsFixed(1)}%',
                            radius: screenWidth < 400 ? 60 : 80,
                            titleStyle: TextStyle(fontSize: 14.0 * fontScale, color: Colors.white),
                          ),
                        ],
                        sectionsSpace: 2,
                        centerSpaceRadius: screenWidth < 400 ? 30 : 40,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.0 * fontScale),
                  Text(
                    'Attendance History',
                    style: TextStyle(fontSize: 18.0 * fontScale, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10.0 * fontScale),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: _buildAttendanceHistoryTable(history, fontScale, null, screenWidth, screenHeight, firebaseService),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAdminAttendanceView(
      BuildContext context,
      FirebaseService firebaseService,
      double fontScale,
      double screenWidth,
      double screenHeight,
      ) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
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
        final users = snapshot.data!.docs;
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: CombineLatestStream.list(
            users.map((user) => firebaseService.calculateAttendanceStats(user.id).map((stats) => {
              'uid': user.id,
              'name': user['name'] ?? 'Unknown',
              'presentPercent': stats['presentPercent'],
              'leavePercent': stats['leavePercent'],
              'absentPercent': stats['absentPercent'],
            })),
          ),
          builder: (context, statsSnapshot) {
            if (statsSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.green));
            }
            if (statsSnapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${statsSnapshot.error}',
                  style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.red),
                ),
              );
            }
            final usersStats = statsSnapshot.data ?? [];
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
                          'Present %',
                          style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Leave %',
                          style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
                        ),
                      ),
                      DataColumn(
                        label: Text(
                          'Absent %',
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
                    rows: usersStats.map((user) {
                      return DataRow(cells: [
                        DataCell(Text(user['name'], style: TextStyle(fontSize: 14.0 * fontScale))),
                        DataCell(Text('${user['presentPercent'].toStringAsFixed(1)}%', style: TextStyle(fontSize: 14.0 * fontScale))),
                        DataCell(Text('${user['leavePercent'].toStringAsFixed(1)}%', style: TextStyle(fontSize: 14.0 * fontScale))),
                        DataCell(Text('${user['absentPercent'].toStringAsFixed(1)}%', style: TextStyle(fontSize: 14.0 * fontScale))),
                        DataCell(
                          Builder(
                            builder: (context) => IconButton(
                              icon: Icon(Icons.edit_square, size: 20.0 * fontScale, color: Colors.blue),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: screenWidth * 0.9, maxHeight: screenHeight * 0.6),
                                    child: EditAttendanceDialog(
                                      studentId: user['uid'],
                                      studentName: user['name'],
                                      firebaseService: firebaseService,
                                      fontScale: fontScale,
                                    ),
                                  ),
                                );
                              },
                              tooltip: 'Edit Attendance',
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

  Widget _buildAttendanceHistoryTable(
      List<Map<String, dynamic>> history,
      double fontScale,
      String? studentId,
      double screenWidth,
      double screenHeight,
      FirebaseService firebaseService,
      ) {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      clipBehavior: Clip.none,
      child: Padding(
        padding: EdgeInsets.all(8.0 * fontScale),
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
                'Date',
                style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Day',
                style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
              ),
            ),
            DataColumn(
              label: Text(
                'Status',
                style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
              ),
            ),
            if (studentId != null)
              DataColumn(
                label: Text(
                  'Actions',
                  style: TextStyle(fontSize: 14.0 * fontScale, fontWeight: FontWeight.bold),
                ),
              ),
          ],
          rows: history.map((record) {
            final date = DateTime.parse(record['date']);
            final day = DateFormat('EEEE').format(date);
            final status = record['status'];
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    record['date'],
                    style: TextStyle(fontSize: 14.0 * fontScale),
                  ),
                ),
                DataCell(
                  Text(
                    day,
                    style: TextStyle(fontSize: 14.0 * fontScale),
                  ),
                ),
                DataCell(
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 14.0 * fontScale,
                      color: _getLeaveStatusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (studentId != null)
                  DataCell(
                    Builder(
                      builder: (BuildContext context) => IconButton(
                        icon: Icon(Icons.edit_square, size: 20.0 * fontScale, color: Colors.blue),
                        onPressed: () async {
                          final studentName = studentId != null
                              ? await firebaseService.getUserName(studentId)
                              : 'User';
                          showDialog(
                            context: context,
                            builder: (context) => ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: screenWidth * 0.9, maxHeight: screenHeight * 0.6),
                              child: EditAttendanceDialog(
                                studentId: studentId,
                                studentName: studentName,
                                firebaseService: firebaseService,
                                fontScale: fontScale,
                              ),
                            ),
                          );
                        },
                        tooltip: 'Edit Attendance',
                      ),
                    ),
                  ),
              ],
            );
          }).toList(),
        ),
      ),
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

class EditAttendanceDialog extends StatefulWidget {
  final String studentId;
  final String studentName;
  final FirebaseService firebaseService;
  final double fontScale;

  const EditAttendanceDialog({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.firebaseService,
    required this.fontScale,
  });

  @override
  State<EditAttendanceDialog> createState() => _EditAttendanceDialogState();
}

class _EditAttendanceDialogState extends State<EditAttendanceDialog> {
  DateTime? selectedDate;
  String? selectedStatus;
  final List<String> statuses = ['Present', 'Absent', 'Leave'];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0 * widget.fontScale),
        side: BorderSide(color: Colors.green, width: 2.0),
      ),
      backgroundColor: Colors.white,
      elevation: 4.0,
      title: Text(
        'Edit Attendance for ${widget.studentName}',
        style: TextStyle(
          fontSize: 18.0 * widget.fontScale,
          fontWeight: FontWeight.bold,
          color: Colors.green[900],
        ),
        textAlign: TextAlign.center,
      ),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: screenWidth * 0.8,
            minWidth: screenWidth * 0.6,
            maxHeight: screenHeight * 0.4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
// Date Picker
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2025, 8, 6),
                    lastDate: DateTime.now(),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: Colors.green,
                            onPrimary: Colors.white,
                            onSurface: Colors.black,
                          ),
                          dialogBackgroundColor: Colors.white,
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (picked != null && picked.weekday != DateTime.sunday) {
                    setState(() {
                      selectedDate = picked;
                    });
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.0 * widget.fontScale,
                    vertical: 10.0 * widget.fontScale,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8.0 * widget.fontScale),
                    border: Border.all(color: Colors.green[700]!, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 18.0 * widget.fontScale,
                        color: Colors.green[700],
                      ),
                      SizedBox(width: 8.0 * widget.fontScale),
                      Text(
                        selectedDate == null
                            ? 'Select Date'
                            : DateFormat('yyyy-MM-dd').format(selectedDate!),
                        style: TextStyle(
                          fontSize: 14.0 * widget.fontScale,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.0 * widget.fontScale),
// Status Dropdown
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
                    value: selectedStatus,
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
                              status == 'Present'
                                  ? Icons.check_circle
                                  : status == 'Absent'
                                  ? Icons.cancel
                                  : Icons.hourglass_empty,
                              color: _getStatusColor(status),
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
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(
              fontSize: 14.0 * widget.fontScale,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        CustomButton(
          text: 'Save',
          onPressed: () async {
            if (selectedDate == null || selectedStatus == null) {
              SnackBarUtils.showError(context, 'Please select date and status');
              return;
            }
            try {
              await widget.firebaseService.updateAttendance(
                widget.studentId,
                DateFormat('yyyy-MM-dd').format(selectedDate!),
                selectedStatus!,
              );
              SnackBarUtils.showSuccess(context, 'Attendance updated');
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
      actionsPadding: EdgeInsets.symmetric(
        horizontal: 16.0 * widget.fontScale,
        vertical: 8.0 * widget.fontScale,
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Absent':
        return Colors.red;
      case 'Leave':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
