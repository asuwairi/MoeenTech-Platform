class ChatMessage {
  final String id;
  final bool fromDoctor;
  final String text;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.fromDoctor,
    required this.text,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String,
        fromDoctor: j['from'] == 'doctor',
        text: (j['text'] ?? '') as String,
        createdAt:
            DateTime.tryParse((j['createdAt'] ?? '') as String)?.toLocal() ??
                DateTime.now(),
      );
}

enum ChatStatus { pending, accepted, declined, closed }

class ChatThread {
  final String id;
  final String patientId;
  final String patientName;
  final String? reason;
  final ChatStatus status;
  final DateTime updatedAt;
  final List<ChatMessage> messages;

  const ChatThread({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.reason,
    required this.status,
    required this.updatedAt,
    required this.messages,
  });

  factory ChatThread.fromJson(Map<String, dynamic> j) => ChatThread(
        id: j['id'] as String,
        patientId: (j['patientId'] ?? '') as String,
        patientName: (j['patientName'] ?? '') as String,
        reason: j['reason'] as String?,
        status: ChatStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => ChatStatus.pending,
        ),
        updatedAt:
            DateTime.tryParse((j['updatedAt'] ?? '') as String)?.toLocal() ??
                DateTime.now(),
        messages: ((j['messages'] ?? const []) as List)
            .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}
