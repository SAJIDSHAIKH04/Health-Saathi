/// The kind of content a chat bubble represents.
enum ChatMessageType { text, guide, procedure, quickAction }

/// A single message in the AI assistant / chat conversation.
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final ChatMessageType type;

  /// Populated when [type] is [ChatMessageType.guide] or [ChatMessageType.procedure];
  /// holds the resolved guide/procedure id so the UI can render a card / open the viewer.
  final String? referenceId;

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.type = ChatMessageType.text,
    this.referenceId,
  }) : timestamp = timestamp ?? DateTime.now();

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String,
      text: json['text'] as String,
      isUser: json['isUser'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
      type: ChatMessageType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ChatMessageType.text,
      ),
      referenceId: json['referenceId'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isUser': isUser,
        'timestamp': timestamp.toIso8601String(),
        'type': type.name,
        'referenceId': referenceId,
      };
}
