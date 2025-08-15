class Validators {

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email';
    }
    return null;
  }


  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Password must contain at least 1 number';
    }
    return null;
  }


  static String? validateConfirmPassword(String? value, String? original) {
    if (value == null || value.trim().isEmpty) {
      return 'Confirm password is required';
    }
    if (value != original) {
      return 'Passwords do not match';
    }
    return null;
  }


  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
      return 'Enter a valid name';
    }
    return null;
  }

  // static String? validateRequired(String? value, {String fieldName = 'Field'}) {
  //   if (value == null || value.trim().isEmpty) {
  //     return '$fieldName is required';
  //   }
  //   return null;
  // }
}
