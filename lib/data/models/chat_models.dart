class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderIsMe,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final bool senderIsMe;
  final String text;
  final DateTime sentAt;
}

class ChatThread {
  const ChatThread({
    required this.id,
    required this.technicianId,
    required this.technicianName,
    required this.profession,
    required this.bookingId,
    required this.unreadCount,
    required this.messages,
  });

  final String id;
  final String technicianId;
  final String technicianName;
  final String profession;
  final String bookingId;
  final int unreadCount;
  final List<ChatMessage> messages;

  String get lastMessage =>
      messages.isEmpty ? 'Start a conversation' : messages.last.text;

  DateTime get updatedAt =>
      messages.isEmpty ? DateTime.now() : messages.last.sentAt;

  String get initials => technicianName
      .trim()
      .split(RegExp(r'\s+'))
      .where((String p) => p.isNotEmpty)
      .take(2)
      .map((String p) => p[0].toUpperCase())
      .join();

  ChatThread copyWith({
    int? unreadCount,
    List<ChatMessage>? messages,
  }) {
    return ChatThread(
      id: id,
      technicianId: technicianId,
      technicianName: technicianName,
      profession: profession,
      bookingId: bookingId,
      unreadCount: unreadCount ?? this.unreadCount,
      messages: messages ?? this.messages,
    );
  }
}
