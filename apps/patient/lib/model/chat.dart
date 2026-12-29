class ChatMessage {
  final String id;
  final bool fromPatient;
  final String text;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.fromPatient,
    required this.text,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
        id: j['id'] as String,
        fromPatient: j['from'] == 'patient',
        text: (j['text'] ?? '') as String,
        createdAt: DateTime.tryParse((j['createdAt'] ?? '') as String)
                ?.toLocal() ??
            DateTime.now(),
      );
}

/// pending → (doctor decides) → accepted | declined; accepted → closed.
enum ChatStatus { pending, accepted, declined, closed }

class ChatThread {
  final String id;
  final String physician;
  final ChatStatus status;
  final List<ChatMessage> messages;

  const ChatThread({
    required this.id,
    required this.physician,
    required this.status,
    required this.messages,
  });

  factory ChatThread.fromJson(Map<String, dynamic> j) => ChatThread(
        id: j['id'] as String,
        physician: (j['physician'] ?? '') as String,
        status: ChatStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => ChatStatus.pending,
        ),
        messages: ((j['messages'] ?? const []) as List)
            .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}
