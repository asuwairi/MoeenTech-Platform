import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';

class AppToast {
  static void success({
    required BuildContext context,
    required String message,
  }) {
    toastification.show(
      context: context,
      type: ToastificationType.success,
      style: ToastificationStyle.flat,
      description: Text(message),
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 3),
      icon: const Icon(Icons.check_circle),
      showProgressBar: false,
    );
  }

  static void error({
    required BuildContext context,
    required String message,
  }) {
    toastification.show(
      context: context,
      type: ToastificationType.error,
      style: ToastificationStyle.flat,
      description: Text(message),
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 3),
      icon: const Icon(Icons.error_outline),
      showProgressBar: false,
    );
  }
}
