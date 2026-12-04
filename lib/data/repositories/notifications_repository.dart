import '../mock/mock_notifications.dart';
import '../models/app_notification.dart';

abstract interface class NotificationsRepository {
  Future<List<AppNotification>> fetchNotifications();
  Future<void> setRead(String id, {required bool isRead});
  Future<void> markAllAsRead();
  Future<void> clearAll();
}

class MockNotificationsRepository implements NotificationsRepository {
  MockNotificationsRepository({
    this.delay = const Duration(milliseconds: 400),
    DateTime? now,
  }) : _items = MockNotifications.build(now ?? DateTime.now());

  final Duration delay;
  List<AppNotification> _items;

  @override
  Future<List<AppNotification>> fetchNotifications() =>
      Future<List<AppNotification>>.delayed(
        delay,
        () => List<AppNotification>.of(_items),
      );

  @override
  Future<void> setRead(String id, {required bool isRead}) async {
    _items = <AppNotification>[
      for (final AppNotification item in _items)
        if (item.id == id) item.copyWith(isRead: isRead) else item,
    ];
  }

  @override
  Future<void> markAllAsRead() async {
    _items = <AppNotification>[
      for (final AppNotification item in _items) item.copyWith(isRead: true),
    ];
  }

  @override
  Future<void> clearAll() async {
    _items = <AppNotification>[];
  }
}
