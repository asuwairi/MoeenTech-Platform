import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/chat.dart';
import 'api_service.dart';

class ChatApiException implements Exception {
  final String message;
  const ChatApiException(this.message);
  @override
  String toString() => message;
}

/// Doctor-side calls for the patient chat requests on the platform API.
class ChatApi {
  ChatApi._();
  static final instance = ChatApi._();

  static const _timeout = Duration(seconds: 8);
  static const _json = {'Content-Type': 'application/json'};
  String get _base => ApiService.baseUrl;

  Map<String, dynamic> _decode(http.Response res) {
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

  Future<List<ChatThread>> threadsFor(String physician) async {
    try {
      final res = await http
          .get(Uri.parse(
              '$_base/api/chats?physician=${Uri.encodeQueryComponent(physician)}'))
          .timeout(_timeout);
      return (_decode(res)['threads'] as List)
          .map((t) => ChatThread.fromJson(t as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _fail(e);
    }
  }

  Future<ChatThread> getThread(String id) async {
    try {
      final res =
          await http.get(Uri.parse('$_base/api/chats/$id')).timeout(_timeout);
      return ChatThread.fromJson(_decode(res)['thread'] as Map<String, dynamic>);
    } catch (e) {
      _fail(e);
    }
  }

  /// action: accept | decline | close
  Future<ChatThread> decide(String id, String action) async {
    try {
      final res = await http
          .patch(
            Uri.parse('$_base/api/chats/$id'),
            headers: _json,
            body: jsonEncode({'action': action}),
          )
          .timeout(_timeout);
      return ChatThread.fromJson(_decode(res)['thread'] as Map<String, dynamic>);
    } catch (e) {
      _fail(e);
    }
  }

  Future<ChatThread> send(String id, String text) async {
    try {
      final res = await http
          .post(
            Uri.parse('$_base/api/chats/$id/messages'),
            headers: _json,
            body: jsonEncode({'from': 'doctor', 'text': text}),
          )
          .timeout(_timeout);
      return ChatThread.fromJson(_decode(res)['thread'] as Map<String, dynamic>);
    } catch (e) {
      _fail(e);
    }
  }
}
