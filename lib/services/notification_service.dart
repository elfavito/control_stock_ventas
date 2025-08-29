import 'package:get/get.dart';
import 'package:flutter/material.dart';

class NotificationService {
  void showSuccess(String title, String message) {
    Get.snackbar(title, message, backgroundColor: Colors.green, colorText: Colors.white, snackPosition: SnackPosition.TOP);
  }

  void showError(String title, String message) {
    Get.snackbar(title, message, backgroundColor: Colors.red, colorText: Colors.white, snackPosition: SnackPosition.TOP);
  }

  void showWarning(String title, String message) {
    Get.snackbar(title, message, backgroundColor: Colors.orange, colorText: Colors.white, snackPosition: SnackPosition.TOP);
  }
}
