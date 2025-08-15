import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/services/auth_service.dart';
import 'package:student_attendance_system/services/firebase_service.dart';
import 'package:student_attendance_system/views/admin/admin_dashboard.dart';
import 'package:student_attendance_system/views/auth/login_screen.dart';
import 'package:student_attendance_system/views/student/student_dashboard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Supabase.initialize(
    url: 'https://nqzscfurheqhrkluxqjc.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5xenNjZnVyaGVxaHJrbHV4cWpjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQyMjAwMzAsImV4cCI6MjA2OTc5NjAzMH0.nzxf70FE8dZcXkf6zNpoIa3d9ZNH4XRRcrrC-_rgeUk',
  );


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Attendance Management',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(stream: AuthService().authStateChanges(),
        builder:(context,snapshot){
        if(snapshot.connectionState == ConnectionState.waiting){
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(),),
          );
        }
        if(!snapshot.hasData){
          return const LoginScreen();
        }
        return FutureBuilder<String>(
          future: FirebaseService().getUserRole(snapshot.data!.uid),
          builder: (context, roleSnapshot) {
            if (roleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (!roleSnapshot.hasData) {
              return const LoginScreen();
            }
            if (roleSnapshot.data == 'admin') {
              return const AdminDashboard();
            } else {
              return const StudentDashboard();
            }
          },
        );

        },
    );
  }
}

