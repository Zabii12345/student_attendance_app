class AttendanceModel {
  final String id;
  final String studentId;
  final String date;
  final String day;
  final String status;
  final String time;

  AttendanceModel({
    required this.id,
    required this.studentId,
    required this.date,
    required this.day,
    required this.status,
    required this.time,
  });

  factory AttendanceModel.fromMap(String id, Map<String, dynamic> data) {
    return AttendanceModel(
      id: id,
      studentId: data['studentId'] ?? '',
      date: data['date'] ?? '',
      day: data['day'] ?? '',
      status: data['status'] ?? '',
      time: data['time'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'date': date,
      'day': day,
      'status': status,
      'time': time,
    };
  }
}