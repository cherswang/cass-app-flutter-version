import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ToastUtil {
  static void showToast(String message, {ToastGravity gravity = ToastGravity.CENTER}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: gravity,
      timeInSecForIosWeb: 1,
      backgroundColor: const Color(0xFF666666),
      textColor: const Color(0xFFFFFFFF),
      fontSize: 16.0,
    );
  }

  static void showSuccess(String message) {
    showToast(message, gravity: ToastGravity.CENTER);
  }

  static void showError(String message) {
    showToast(message, gravity: ToastGravity.CENTER);
  }

  static void showWarning(String message) {
    showToast(message, gravity: ToastGravity.CENTER);
  }

  static void showInfo(String message) {
    showToast(message, gravity: ToastGravity.CENTER);
  }
}
