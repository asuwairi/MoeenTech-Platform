import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';
import '../l10n/app_localizations.dart';

class AppToast {
  static void success({
    required BuildContext context,
    required String message,
    String? title,
  }) {
    toastification.show(
      context: context,
      type: ToastificationType.success,
      style: ToastificationStyle.flat,
      title: title != null ? Text(title) : null,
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

  static void emergency({
    required BuildContext context,
    required String risk,
    required String recommendation,
    required DateTime date,
  }) {
    final s = S.of(context);
    toastification.show(
      context: context,
      type: ToastificationType.error,
      style: ToastificationStyle.flat,
      alignment: Alignment.topCenter,
      autoCloseDuration: const Duration(seconds: 6),
      icon: const Icon(Icons.warning_amber_rounded, color: Colors.red),
      title: Text(
        '${s.riskLevelLabel}: $risk',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.red,
          fontSize: 16,
        ),
      ),
      description: Text(
        '${s.dateLabel}: ${date.toLocal().toString().split('.').first}\n$recommendation',
        style: const TextStyle(color: Colors.black87, fontSize: 14),
      ),
    );
  }
}
