import 'package:firebase/ui/utils/app_constants.dart';

///  form validation functions
class Validators {
  /// Validates email format
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  /// Validates password strength
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < AppConstants.minPasswordLength) {
      return 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }

    if (value.length > AppConstants.maxPasswordLength) {
      return 'Password cannot exceed ${AppConstants.maxPasswordLength} characters';
    }

    return null;
  }

  /// Validates confirm password
  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  /// Validates task title
  static String? validateTaskTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Task title is required';
    }

    if (value.length > AppConstants.maxTaskTitleLength) {
      return 'Title cannot exceed ${AppConstants.maxTaskTitleLength} characters';
    }

    return null;
  }

  /// Validates task description (optional field)
  static String? validateTaskDescription(String? value) {
    if (value != null && value.length > AppConstants.maxTaskDescriptionLength) {
      return 'Description cannot exceed ${AppConstants.maxTaskDescriptionLength} characters';
    }

    return null;
  }
}