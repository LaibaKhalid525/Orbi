import 'package:uuid/uuid.dart';

enum MessageSender { user, assistant }

class MessageModel {
  final String id;
  final String content;
  final MessageSender sender;
  final DateTime timestamp;

  MessageModel({
    String? id,
    required this.content,
    required this.sender,
    DateTime? timestamp,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      content: json['content'] ?? '',
      sender: json['sender'] == 'user' ? MessageSender.user : MessageSender.assistant,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'sender': sender == MessageSender.user ? 'user' : 'assistant',
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
