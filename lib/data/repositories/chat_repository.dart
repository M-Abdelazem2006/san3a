import '../mock/mock_chat_data.dart';
import '../models/chat_models.dart';

abstract interface class ChatRepository {
  List<ChatThread> getThreads();
  ChatThread openOrCreateThread({
    required String technicianId,
    required String technicianName,
    required String profession,
    String bookingId = 'New Inquiry',
  });
  void sendMessage(String threadId, String text);
  void markRead(String threadId);
}

class MockChatRepository implements ChatRepository {
  MockChatRepository._();

  static final MockChatRepository instance = MockChatRepository._();

  final List<ChatThread> _threads = MockChatData.build(DateTime.now());

  @override
  List<ChatThread> getThreads() => List<ChatThread>.unmodifiable(_threads);

  @override
  ChatThread openOrCreateThread({
    required String technicianId,
    required String technicianName,
    required String profession,
    String bookingId = 'New Inquiry',
  }) {
    for (final ChatThread t in _threads) {
      if (t.technicianId == technicianId) return t;
    }
    final ChatThread created = ChatThread(
      id: 'c${_threads.length + 1}',
      technicianId: technicianId,
      technicianName: technicianName,
      profession: profession,
      bookingId: bookingId,
      unreadCount: 0,
      messages: <ChatMessage>[
        ChatMessage(
          id: 'm_${DateTime.now().millisecondsSinceEpoch}',
          senderIsMe: false,
          text:
              'Hello! I am $technicianName ($profession). How can I help you today?',
          sentAt: DateTime.now(),
        ),
      ],
    );
    _threads.insert(0, created);
    return created;
  }

  @override
  void sendMessage(String threadId, String text) {
    final int idx = _threads.indexWhere((ChatThread t) => t.id == threadId);
    if (idx == -1) return;
    final ChatThread current = _threads[idx];
    final DateTime now = DateTime.now();
    final List<ChatMessage> updated = List<ChatMessage>.of(current.messages)
      ..add(
        ChatMessage(
          id: 'm_${now.microsecondsSinceEpoch}',
          senderIsMe: true,
          text: text.trim(),
          sentAt: now,
        ),
      )
      ..add(
        ChatMessage(
          id: 'm_reply_${now.microsecondsSinceEpoch}',
          senderIsMe: false,
          text: 'Got it! I will confirm the details with you shortly.',
          sentAt: now.add(const Duration(seconds: 1)),
        ),
      );
    _threads[idx] = current.copyWith(messages: updated, unreadCount: 0);
  }

  @override
  void markRead(String threadId) {
    final int idx = _threads.indexWhere((ChatThread t) => t.id == threadId);
    if (idx == -1) return;
    _threads[idx] = _threads[idx].copyWith(unreadCount: 0);
  }
}
