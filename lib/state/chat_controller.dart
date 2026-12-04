import 'package:flutter/foundation.dart';

import '../data/models/chat_models.dart';
import '../data/repositories/chat_repository.dart';

class ChatController extends ChangeNotifier {
  ChatController._();

  static final ChatController instance = ChatController._();

  final ChatRepository _repository = MockChatRepository.instance;

  List<ChatThread> get threads => _repository.getThreads();

  int get totalUnread =>
      threads.fold<int>(0, (int sum, ChatThread t) => sum + t.unreadCount);

  ChatThread openOrCreateThread({
    required String technicianId,
    required String technicianName,
    required String profession,
    String bookingId = 'New Inquiry',
  }) {
    final ChatThread thread = _repository.openOrCreateThread(
      technicianId: technicianId,
      technicianName: technicianName,
      profession: profession,
      bookingId: bookingId,
    );
    notifyListeners();
    return thread;
  }

  void sendMessage(String threadId, String text) {
    if (text.trim().isEmpty) return;
    _repository.sendMessage(threadId, text);
    notifyListeners();
  }

  void markRead(String threadId) {
    _repository.markRead(threadId);
    notifyListeners();
  }
}
