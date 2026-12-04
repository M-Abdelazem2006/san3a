import 'package:flutter/material.dart';

import '../../data/repositories/home_repository.dart';
import '../../state/bookings_controller.dart';
import '../../state/chat_controller.dart';
import '../account/profile_screen.dart';
import '../bookings/bookings_screen.dart';
import '../chat/chat_list_screen.dart';
import '../home/home_screen.dart';

/// Main bottom-navigation shell hosting all 4 live tabs:
/// Home | Bookings | Chat | Profile.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.homeRepository});

  final HomeRepository homeRepository;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final BookingsController bookings = BookingsController.instance;
    final ChatController chat = ChatController.instance;

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          HomeScreen(repository: widget.homeRepository),
          const BookingsScreen(),
          const ChatListScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[bookings, chat]),
        builder: (BuildContext context, _) {
          final int activeBookings = bookings.bookings
              .where((b) => !b.isCompleted)
              .length;
          final int unreadMessages = chat.totalUnread;

          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (int value) =>
                setState(() => _index = value),
            destinations: <NavigationDestination>[
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: activeBookings > 0,
                  label: Text('$activeBookings'),
                  child: const Icon(Icons.event_note_outlined),
                ),
                selectedIcon: const Icon(Icons.event_note),
                label: 'Bookings',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unreadMessages > 0,
                  label: Text('$unreadMessages'),
                  child: const Icon(Icons.chat_bubble_outline),
                ),
                selectedIcon: const Icon(Icons.chat_bubble),
                label: 'Chat',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}
