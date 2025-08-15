import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:student_attendance_system/models/user_model.dart';
import 'package:student_attendance_system/services/firebase_service.dart';

class UserProvider with ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();
  UserModel? _user;

  UserProvider(String uid) {
    _firebaseService.getUserData(uid).listen((snapshot) {
      if (snapshot.exists) {
        _user = UserModel.fromMap(snapshot.data() as Map<String, dynamic>);
        notifyListeners();
      }
    });
  }

  UserModel? get user => _user;

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    try {
      await _firebaseService.updateStudent(uid, data);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}