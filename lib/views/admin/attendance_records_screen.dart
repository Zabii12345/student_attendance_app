import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/models/attendance_model.dart';
import 'package:student_attendance_system/services/firebase_service.dart';
import 'package:student_attendance_system/utils/snackbars.dart';
import 'package:student_attendance_system/widgets/custom_button.dart';
import 'package:student_attendance_system/utils/date_utils.dart';

class AttendanceRecordsScreen extends StatelessWidget {
  const AttendanceRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();
    final double fontScale = MediaQuery.of(context).size.width < 600 ? 0.9 : 1.0;
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Attendance Records',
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
      body: Padding(
        padding: EdgeInsets.all(16.0 * fontScale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Attendance List',
              style: TextStyle(
                fontSize: 24.0 * fontScale,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            SizedBox(height: 20.0 * fontScale),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firebaseService.getAllAttendanceRecords(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.green));
                  }
                  if (snapshot.hasError) {
                    print('StreamBuilder error: ${snapshot.error}'); // Debug log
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
                  'No attendance records found.',
                  style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.grey[600]),
                  ),
                  );
                  }
                  final records = snapshot.data!.docs
                      .map((doc) => AttendanceModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
                      .toList();
                  return FutureBuilder<List<Map<String, dynamic>>>(
                  future: firebaseService.getStudentsNames(records),
                  builder: (context, nameSnapshot) {
                  if (nameSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.green));
                  }
                  if (nameSnapshot.hasError) {
                  print('Error fetching student names: ${nameSnapshot.error}'); // Debug log
                  return Center(
                  child: Text(
                  'Error: ${nameSnapshot.error}',
                  style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.red),
                  ),
                  );
                  }
                  final studentNames = nameSnapshot.data ?? [];
                  return LayoutBuilder(
                  builder: (context, constraints) {
                  return SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                  child: DataTable(
                  columnSpacing: screenWidth < 600 ? 23.0 : 40.0,
                  border: TableBorder.all(
                  color: Colors.green,
                  width: 2.0,
                  borderRadius: BorderRadius.circular(10.0),
                  ),
                  headingRowColor: WidgetStatePropertyAll(Colors.grey[200]),
                  columns: [
                  DataColumn(
                  label: Text(
                  'Student Name',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0 * fontScale),
                  ),
                  ),
                  DataColumn(
                  label: Text(
                  'Date',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0 * fontScale),
                  ),
                  ),
                  DataColumn(
                  label: Text(
                  'Status',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0 * fontScale),
                  ),
                  ),
                  DataColumn(
                  label: Text(
                  'Actions',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.0 * fontScale),
                  ),
                  ),
                  ],
                  rows: records.asMap().entries.map((entry) {
                  final index = entry.key;
                  final record = entry.value;
                  final studentName = studentNames.length > index
                  ? studentNames[index]['name'] ?? 'N/A'
                      : 'N/A';
                  return DataRow(
                  cells: [
                  DataCell(Text(studentName, style: TextStyle(fontSize: 14.0 * fontScale))),
                  DataCell(Text(record.date, style: TextStyle(fontSize: 14.0 * fontScale))),
                  DataCell(Text(record.status, style: TextStyle(fontSize: 14.0 * fontScale))),
                  DataCell(
                  Builder(
                  builder: (BuildContext buttonContext) => IconButton(
                  icon: Icon(Icons.edit_square, color: Colors.blue, size: 20.0 * fontScale),
                  onPressed: () {
                  print('Edit button pressed for attendance record: ${record.id}'); // Debug log
                  try {
                  showModalBottomSheet(
                  context: buttonContext,
                  isScrollControlled: true,
                  useSafeArea: true,
                  shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  builder: (BuildContext bottomSheetContext) {
                  print('Building Edit Attendance Bottom Sheet for record: ${record.id}'); // Debug log
                  return ConstrainedBox(
                  constraints: BoxConstraints(
                  maxWidth: screenWidth * 0.9,
                  maxHeight: screenHeight * 0.6,
                  ),
                  child: EditAttendanceBottomSheet(
                  record: record,
                  studentName: studentName,
                  firebaseService: firebaseService,
                  ),
                  );
                  },
                  );
                  } catch (e) {
                  print('Error opening Edit Attendance Bottom Sheet: $e'); // Debug log
                  SnackBarUtils.showError(context, 'Failed to open edit form: $e');
                  }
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
                  ),
                  );
                  },
                  );
                  },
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

class EditAttendanceBottomSheet extends StatefulWidget {
  final AttendanceModel record;
  final String studentName;
  final FirebaseService firebaseService;

  const EditAttendanceBottomSheet({
    super.key,
    required this.record,
    required this.studentName,
    required this.firebaseService,
  });

  @override
  State<EditAttendanceBottomSheet> createState() => _EditAttendanceBottomSheetState();
}

class _EditAttendanceBottomSheetState extends State<EditAttendanceBottomSheet> {
  String _selectedStatus = 'Present';
  final TextEditingController _dateController = TextEditingController();
  final double fontScale = 1.0; // Adjusted based on screen size in build

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.record.status;
    _dateController.text = widget.record.date;
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double fontScale = MediaQuery.of(context).size.width < 600 ? 0.9 : 1.0;
    try {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16.0 * fontScale,
                  left: 16.0 * fontScale,
                  right: 16.0 * fontScale,
                  top: 16.0 * fontScale,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40.0,
                      height: 5.0,
                      margin: EdgeInsets.only(bottom: 10.0 * fontScale),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                    ),
                    Text(
                      'Edit Attendance for ${widget.studentName}',
                      style: TextStyle(
                        fontSize: 20.0 * fontScale,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    SizedBox(height: 20.0 * fontScale),
                    TextField(
                      controller: _dateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'Date',
                        hintText: 'Date',
                        prefixIcon: const Icon(Icons.calendar_today, color: Colors.green),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: const BorderSide(color: Colors.green),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: const BorderSide(color: Colors.green),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: const BorderSide(color: Colors.grey),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: const BorderSide(color: Colors.green, width: 2.0),
                        ),
                        labelStyle: TextStyle(color: Colors.green, fontSize: 14.0 * fontScale),
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 14.0 * fontScale),
                      ),
                    ),
                    SizedBox(height: 10.0 * fontScale),
                    DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Status',
                        prefixIcon: const Icon(Icons.check_circle_outline, color: Colors.green),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: const BorderSide(color: Colors.green),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: const BorderSide(color: Colors.green),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: const BorderSide(color: Colors.green, width: 2.0),
                        ),
                        labelStyle: TextStyle(color: Colors.green, fontSize: 14.0 * fontScale),
                      ),
                      items: ['Present', 'Absent', 'Leave'].map((status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(status, style: TextStyle(fontSize: 14.0 * fontScale)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedStatus = value;
                          });
                        }
                      },
                    ),
                    SizedBox(height: 20.0 * fontScale),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: TextStyle(color: Colors.grey, fontSize: 16.0 * fontScale),
                          ),
                        ),
                        SizedBox(width: 10.0 * fontScale),
                        CustomButton(
                          text: 'Save',
                          onPressed: () async {
                            try {
                              await widget.firebaseService.updateAttendance(
                                widget.record.studentId,
                                widget.record.date,
                                _selectedStatus,
                              );
                              Navigator.pop(context);
                              SnackBarUtils.showSuccess(context, 'Attendance updated successfully!');
                            } catch (e) {
                              print('Error updating attendance: $e'); // Debug log
                              SnackBarUtils.showError(context, 'Error: $e');
                            }
                          },
                          backgroundColor: Colors.green,
                          textColor: Colors.white,
                          fontSize: 14.0 * fontScale,
                        ),
                      ],
                    ),
                    SizedBox(height: 16.0 * fontScale),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      print('Error building Edit Attendance Bottom Sheet: $e'); // Debug log
      return Center(
        child: Text(
          'Error rendering form. Please try again.',
          style: TextStyle(fontSize: 16.0 * fontScale, color: Colors.red),
        ),
      );
    }
  }
}