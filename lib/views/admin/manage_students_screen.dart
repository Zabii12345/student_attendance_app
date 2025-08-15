import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/services/firebase_service.dart';
import 'package:student_attendance_system/utils/snackbars.dart';
import 'package:student_attendance_system/widgets/custom_button.dart';
import 'package:student_attendance_system/widgets/custom_textfield.dart';

class ManageStudentsScreen extends StatelessWidget {
  const ManageStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();

    void showAddStudentBottomSheet(BuildContext context) {
      print('Opening Add Student Bottom Sheet'); // Debug log
      try {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (BuildContext bottomSheetContext) {
            print('Building Add Student Bottom Sheet'); // Debug log
            return AddStudentBottomSheet(firebaseService: firebaseService);
          },
        );
      } catch (e) {
        print('Error opening Add Student Bottom Sheet: $e'); // Debug log
        SnackBarUtils.showError(context, 'Failed to open add student form: $e');
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Manage Students',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Student List',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firebaseService.getStudents(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    print('StreamBuilder error: ${snapshot.error}'); // Debug log
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No students found. Add a student to start.'));
                  }
                  final students = snapshot.data!.docs;
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      child: DataTable(
                        border: TableBorder.all(
                          color: Colors.green,
                          width: 2,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        headingRowColor: WidgetStatePropertyAll(Colors.grey[200]),
                        columns: const [
                          DataColumn(
                            label: Text('Name', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          DataColumn(
                            label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          DataColumn(
                            label: Text('Phone', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                          DataColumn(
                            label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ],
                        rows: students.map((studentDoc) {
                          final student = studentDoc.data() as Map<String, dynamic>;
                          final studentId = studentDoc.id;
                          print('Rendering student: $studentId, data: $student'); // Debug log
                          return DataRow(
                            cells: [
                              DataCell(Text(student['name'] ?? 'N/A')),
                              DataCell(Text(student['email'] ?? 'N/A')),
                              DataCell(Text(student['phone'] ?? 'N/A')),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Builder(
                                      builder: (BuildContext buttonContext) => IconButton(
                                        icon: const Icon(Icons.edit_square, color: Colors.blue),
                                        onPressed: () {
                                          print('Edit button pressed for student: $studentId'); // Debug log
                                          try {
                                            showModalBottomSheet(
                                              context: buttonContext,
                                              isScrollControlled: true,
                                              useSafeArea: true,
                                              shape: const RoundedRectangleBorder(
                                                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                              ),
                                              builder: (BuildContext bottomSheetContext) {
                                                print('Building Edit Student Bottom Sheet for student: $studentId'); // Debug log
                                                return EditStudentBottomSheet(
                                                  studentId: studentId,
                                                  name: student['name'] ?? 'N/A',
                                                  email: student['email'] ?? 'N/A',
                                                  phone: student['phone'] ?? '',
                                                  firebaseService: firebaseService,
                                                );
                                              },
                                            );
                                          } catch (e) {
                                            print('Error opening Edit Student Bottom Sheet: $e'); // Debug log
                                            SnackBarUtils.showError(context, 'Failed to open edit student form: $e');
                                          }
                                        },
                                        tooltip: 'Edit Student',
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_forever, color: Colors.red),
                                      onPressed: () {
                                        print('Delete button pressed for student: $studentId'); // Debug log
                                        showDialog(
                                          context: context,
                                          builder: (context) => DeleteStudentDialog(
                                            studentId: studentId,
                                            firebaseService: firebaseService,
                                          ),
                                        );
                                      },
                                      tooltip: 'Delete Student',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Builder(
        builder: (BuildContext fabContext) => FloatingActionButton(
          onPressed: () => showAddStudentBottomSheet(fabContext),
          backgroundColor: Colors.green,
          child: const Icon(Icons.add, color: Colors.white),
          tooltip: 'Add New Student',
        ),
      ),
    );
  }
}

class AddStudentBottomSheet extends StatelessWidget {
  final FirebaseService firebaseService;

  AddStudentBottomSheet({super.key, required this.firebaseService});

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    try {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          child: SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height * 0.4, // Ensure minimum height
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                    left: 16,
                    right: 16,
                    top: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const Text(
                        'Add New Student',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: nameController,
                        hintText: 'Enter student name',
                        labeltext: 'Name',
                        prefixicon: const Icon(Icons.person_outline, color: Colors.green),
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: emailController,
                        hintText: 'Enter student email',
                        labeltext: 'Email',
                        prefixicon: const Icon(Icons.email_outlined, color: Colors.green),
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: phoneController,
                        hintText: 'Enter phone number',
                        labeltext: 'Phone Number',
                        prefixicon: const Icon(Icons.phone_outlined, color: Colors.green),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel', style: TextStyle(color: Colors.grey, fontSize: 16)),
                          ),
                          const SizedBox(width: 10),
                          CustomButton(
                            text: 'Add Student',
                            onPressed: () async {
                              if (nameController.text.trim().isEmpty || emailController.text.trim().isEmpty) {
                                SnackBarUtils.showError(context, 'Name and email are required.');
                                return;
                              }
                              try {
                                await firebaseService.addStudent({
                                  'name': nameController.text.trim(),
                                  'email': emailController.text.trim(),
                                  'phone': phoneController.text.trim(),
                                  'role': 'user',
                                  'createdAt': DateTime.now(),
                                });
                                Navigator.pop(context);
                                SnackBarUtils.showSuccess(context, 'Student added successfully!');
                              } catch (e) {
                                print('Error adding student: $e'); // Debug log
                                SnackBarUtils.showError(context, 'Error: $e');
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      print('Error building Add Student Bottom Sheet: $e'); // Debug log
      return const Center(child: Text('Error rendering form. Please try again.'));
    }
  }
}

class EditStudentBottomSheet extends StatelessWidget {
  final String studentId;
  final String name;
  final String email;
  final String phone;
  final FirebaseService firebaseService;

  EditStudentBottomSheet({
    super.key,
    required this.studentId,
    required this.name,
    required this.email,
    required this.phone,
    required this.firebaseService,
  });

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    try {
      nameController.text = name;
      emailController.text = email;
      phoneController.text = phone;

      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          child: SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height * 0.4, // Ensure minimum height
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                    left: 16,
                    right: 16,
                    top: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const Text(
                        'Edit Student',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: nameController,
                        hintText: 'Enter student name',
                        labeltext: 'Name',
                        prefixicon: const Icon(Icons.person_outline, color: Colors.green),
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: emailController,
                        hintText: 'Enter student email',
                        labeltext: 'Email',
                        prefixicon: const Icon(Icons.email_outlined, color: Colors.green),
                      ),
                      const SizedBox(height: 10),
                      CustomTextField(
                        controller: phoneController,
                        hintText: 'Enter phone number',
                        labeltext: 'Phone Number',
                        prefixicon: const Icon(Icons.phone_outlined, color: Colors.green),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel', style: TextStyle(color: Colors.grey, fontSize: 16)),
                          ),
                          const SizedBox(width: 10),
                          CustomButton(
                            text: 'Save',
                            onPressed: () async {
                              if (nameController.text.trim().isEmpty || emailController.text.trim().isEmpty) {
                                SnackBarUtils.showError(context, 'Name and email are required.');
                                return;
                              }
                              try {
                                await firebaseService.updateStudent(studentId, {
                                  'name': nameController.text.trim(),
                                  'email': emailController.text.trim(),
                                  'phone': phoneController.text.trim(),
                                });
                                Navigator.pop(context);
                                SnackBarUtils.showSuccess(context, 'Student updated successfully!');
                              } catch (e) {
                                print('Error updating student: $e'); // Debug log
                                SnackBarUtils.showError(context, 'Error: $e');
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } catch (e) {
      print('Error building Edit Student Bottom Sheet: $e'); // Debug log
      return const Center(child: Text('Error rendering form. Please try again.'));
    }
  }
}

class DeleteStudentDialog extends StatelessWidget {
  final String studentId;
  final FirebaseService firebaseService;

  const DeleteStudentDialog({super.key, required this.studentId, required this.firebaseService});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Delete Student', style: TextStyle(fontWeight: FontWeight.bold)),
      content: const Text('Are you sure you want to delete this student? This action cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () async {
            try {
              await firebaseService.deleteStudent(studentId);
              Navigator.pop(context);
              SnackBarUtils.showSuccess(context, 'Student deleted successfully!');
            } catch (e) {
              print('Error deleting student: $e'); // Debug log
              SnackBarUtils.showError(context, 'Error: $e');
            }
          },
          child: const Text('Delete'),
        ),
      ],
    );
  }
}

// Extension to FirebaseService for student list
extension on FirebaseService {
  Stream<QuerySnapshot> getStudents() {
    return FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: 'user')
        .snapshots();
  }
}