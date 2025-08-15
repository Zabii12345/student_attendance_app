import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:student_attendance_system/services/firebase_service.dart';
import 'package:student_attendance_system/utils/snackbars.dart';
import 'package:student_attendance_system/widgets/custom_button.dart';
import 'package:student_attendance_system/widgets/custom_textfield.dart';

class LeaveRequestScreen extends StatefulWidget {
  const LeaveRequestScreen({super.key});

  @override
  State<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends State<LeaveRequestScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final TextEditingController _reasonController = TextEditingController();
  DateTime? _selectedFromDate;
  DateTime? _selectedToDate;
  bool isLoading = false;

  Future<void> _requestLeave() async {
    if (_reasonController.text.trim().isEmpty || _selectedFromDate == null || _selectedToDate == null) {
      SnackBarUtils.showError(context, 'Please fill all fields.');
      return;
    }
    setState(() => isLoading = true);
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      await _firebaseService.requestLeave(
        studentId: uid,
        startDate: DateFormat('yyyy-MM-dd').format(_selectedFromDate!),
        endDate: DateFormat('yyyy-MM-dd').format(_selectedToDate!),
        reason: _reasonController.text.trim(),
      );
      SnackBarUtils.showSuccess(context, 'Leave request submitted!');
      _reasonController.clear();
      setState(() {
        _selectedFromDate = null;
        _selectedToDate = null;
      });
    } catch (e) {
      SnackBarUtils.showError(context, 'Error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Leave', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.green,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              controller: _reasonController,
              hintText: 'Enter reason for leave',
              labeltext: 'Reason',
              prefixicon: const Icon(Icons.comment),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Select Date Range',
              onPressed: () async {
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() {
                    _selectedFromDate = picked.start;
                    _selectedToDate = picked.end;
                  });
                }
              },
            ),
            if (_selectedFromDate != null && _selectedToDate != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'From: ${DateFormat('yyyy-MM-dd').format(_selectedFromDate!)} to ${DateFormat('yyyy-MM-dd').format(_selectedToDate!)}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            const SizedBox(height: 20),
            CustomButton(
              text: 'Submit Leave Request',
              onPressed: isLoading ? () async {} : _requestLeave,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }
}