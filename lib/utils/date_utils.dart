import 'package:intl/intl.dart';

class MyDateUtils {
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatDay(DateTime date) {
    return DateFormat('EEEE').format(date);
  }

  static String formatTimestamp(DateTime date) {
    return DateTime.now().toIso8601String();
  }
}