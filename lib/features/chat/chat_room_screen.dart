import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/chat_models.dart';
import '../../state/chat_controller.dart';

/// In-app chat room with a technician (simulated local auto-reply).
class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key, required this.thread});

  final ChatThread thread;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _input = TextEditingController();

  @override
  void initState() {
    super.initState();
    ChatController.instance.markRead(widget.thread.id);
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _send() {
    final String text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    ChatController.instance.sendMessage(widget.thread.id, text);
  }

  @override
  Widget build(BuildContext context) {
    final ChatController controller = ChatController.instance;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: <Widget>[
            Text(
              widget.thread.technicianName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${widget.thread.profession} • ${widget.thread.bookingId}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: ListenableBuilder(
                    listenable: controller,
                    builder: (BuildContext context, _) {
                      final ChatThread current = controller.threads.firstWhere(
                        (ChatThread t) => t.id == widget.thread.id,
                        orElse: () => widget.thread,
                      );
                      return ListView.builder(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: current.messages.length,
                        itemBuilder: (BuildContext context, int index) {
                          final ChatMessage msg = current.messages[index];
                          return Align(
                            alignment: msg.senderIsMe
                                ? AlignmentDirectional.centerEnd
                                : AlignmentDirectional.centerStart,
                            child: Container(
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                              constraints: const BoxConstraints(
                                maxWidth: AppSizes.chatBubbleMaxWidth,
                              ),
                              decoration: BoxDecoration(
                                color: msg.senderIsMe
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.surfaceContainerHighest,
                                borderRadius: AppRadius.mdAll,
                              ),
                              child: Text(
                                msg.text,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: msg.senderIsMe
                                      ? theme.colorScheme.onPrimary
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _input,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Write a message...',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton.filled(
                        onPressed: _send,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
