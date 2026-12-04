import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/widgets/ux_states.dart';
import '../../data/models/chat_models.dart';
import '../../state/chat_controller.dart';

/// Full Chat tab replacing the old "Coming Soon" placeholder.
class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChatController controller = ChatController.instance;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
            child: ListenableBuilder(
              listenable: controller,
              builder: (BuildContext context, _) {
                final List<ChatThread> threads = controller.threads;
                if (threads.isEmpty) {
                  return const AppEmptyWidget(
                    title: 'No conversations yet',
                    subtitle:
                        'Open any technician profile and tap Message to start chatting.',
                    icon: Icons.chat_bubble_outline,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: threads.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (BuildContext context, int index) {
                    final ChatThread thread = threads[index];
                    return AnimatedListItem(
                      index: index,
                      child: Card(
                        child: ListTile(
                          onTap: () {
                            controller.markRead(thread.id);
                            Navigator.pushNamed(
                              context,
                              AppRoutes.chatRoom,
                              arguments: thread,
                            );
                          },
                          contentPadding: const EdgeInsets.all(AppSpacing.md),
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primaryContainer,
                            foregroundColor:
                                theme.colorScheme.onPrimaryContainer,
                            child: Text(thread.initials),
                          ),
                          title: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  thread.technicianName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                thread.bookingId,
                                style: theme.textTheme.labelSmall,
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.xs,
                            ),
                            child: Text(
                              thread.lastMessage,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          trailing: thread.unreadCount > 0
                              ? Badge(label: Text('${thread.unreadCount}'))
                              : const Icon(Icons.chevron_right),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
