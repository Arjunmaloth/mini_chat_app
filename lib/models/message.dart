class Message {
  final int id;
  final String content;
  final bool isSender;
  final String? senderName;
  final DateTime timestamp;

  Message({
    required this.id,
    required this.content,
    required this.isSender,
    this.senderName,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
