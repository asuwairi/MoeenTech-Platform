import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/chat.dart';

class ChatApiException implements Exception {
  final String message;
  const ChatApiException(this.message);
  @override
  String toString() => message;
}

class ApiService {
  ApiService._();
  static final instance = ApiService._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'http://localhost:3001',
  );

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
      // ignore: avoid_print
      print('ApiService.submitHealthCheck failed: ${res.statusCode} ${res.body}');
      return null;
    } catch (e) {
      // ignore: avoid_print
      print('ApiService.submitHealthCheck error: $e');
      return null;
    }
  }

  // ---- Doctor chat -------------------------------------------------------

  static const _timeout = Duration(seconds: 8);
  static const _json = {'Content-Type': 'application/json'};

  Future<Map<String, dynamic>> _decode(http.Response res) async {
    final body = jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300 && body is Map) {
      return body.cast<String, dynamic>();
    }
    throw ChatApiException(
      body is Map && body['error'] is String
          ? body['error'] as String
          : 'HTTP ${res.statusCode}',
    );
  }

  Never _fail(Object e) {
    if (e is ChatApiException) throw e;
    throw const ChatApiException('network');
  }

  /// Most recent chat thread for this patient, or null if none yet.
  Future<ChatThread?> latestThread(String patientId) async {
    try {
      final res = await http
          .get(Uri.parse(
              '$baseUrl/api/chats?patientId=${Uri.encodeQueryComponent(patientId)}'))
          .timeout(_timeout);
      final list = (await _decode(res))['threads'] as List;
      if (list.isEmpty) return null;
      return ChatThread.fromJson(list.first as Map<String, dynamic>);
    } catch (e) {
      _fail(e);
    }
  }

  /// Ask the doctor for a chat. The doctor must accept before messages flow.
  Future<ChatThread> requestChat({
    required String patientId,
    required String patientName,
    required String physician,
    String? reason,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/api/chats'),
            headers: _json,
            body: jsonEncode({
              'patientId': patientId,
              'patientName': patientName,
              'physician': physician,
              if (reason != null && reason.trim().isNotEmpty)
                'reason': reason.trim(),
            }),
          )
          .timeout(_timeout);
      return ChatThread.fromJson(
          (await _decode(res))['thread'] as Map<String, dynamic>);
    } catch (e) {
      _fail(e);
    }
  }

  Future<ChatThread> getThread(String id) async {
    try {
      final res =
          await http.get(Uri.parse('$baseUrl/api/chats/$id')).timeout(_timeout);
      return ChatThread.fromJson(
          (await _decode(res))['thread'] as Map<String, dynamic>);
    } catch (e) {
      _fail(e);
    }
  }

  Future<ChatThread> sendMessage(String id, String text) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/api/chats/$id/messages'),
            headers: _json,
            body: jsonEncode({'from': 'patient', 'text': text}),
          )
          .timeout(_timeout);
      return ChatThread.fromJson(
          (await _decode(res))['thread'] as Map<String, dynamic>);
    } catch (e) {
      _fail(e);
    }
  }
}
