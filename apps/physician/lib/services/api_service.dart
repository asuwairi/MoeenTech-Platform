import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ApiService {
  ApiService._();
  static final instance = ApiService._();

  /// Platform local API (Next.js on port 3001).
  static const baseUrl = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'http://localhost:3001',
  );

  Future<String> uploadImage(XFile file) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return 'uploaded://${file.name}';
  }

  /// Pushes a completed health check into the platform local DB.
  Future<Map<String, dynamic>?> submitHealthCheck(
    Map<String, dynamic> payload,
  ) async {
    final uri = Uri.parse('$baseUrl/api/cases');
    try {
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        final body = jsonDecode(res.body);
        if (body is Map<String, dynamic>) return body;
      }
      // Keep app usable offline / if platform is down.
      // ignore: avoid_print
      print('ApiService.submitHealthCheck failed: ${res.statusCode} ${res.body}');
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('ApiService.submitHealthCheck error: $e');
      return null;
    }
  }
}
