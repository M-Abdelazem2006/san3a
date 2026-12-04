import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:san3a/data/models/app_notification.dart';
import 'package:san3a/data/models/app_user.dart';
import 'package:san3a/data/models/booking.dart';
import 'package:san3a/data/models/chat_models.dart';
import 'package:san3a/data/models/service_item.dart';
import 'package:san3a/data/repositories/auth_repository.dart';
import 'package:san3a/data/repositories/booking_repository.dart';
import 'package:san3a/data/repositories/chat_repository.dart';
import 'package:san3a/data/repositories/home_repository.dart';
import 'package:san3a/data/repositories/notifications_repository.dart';

const HomeService _service = HomeService(
  id: 'plumbing',
  name: 'Plumbing',
  description: 'Leak detection and pipe repair.',
  icon: Icons.plumbing,
  minPrice: 200,
  maxPrice: 450,
);

void main() {
  group('MockHomeRepository', () {
    const MockHomeRepository repository = MockHomeRepository(
      delay: Duration.zero,
    );

    test('fetches the full mock home payload', () async {
      final home = await repository.fetchHome();
      expect(home.location, isNotEmpty);
      expect(home.categories, isNotEmpty);
      expect(home.offers, isNotEmpty);
      expect(home.technicians, isNotEmpty);
    });

    test('finds a technician by id and returns null otherwise', () {
      expect(repository.findTechnicianById('t1')?.name, 'Mahmoud Hassan');
      expect(repository.findTechnicianById('missing'), isNull);
    });
  });

  group('MockBookingRepository', () {
    final MockBookingRepository repository = MockBookingRepository.instance;

    test('creates, finds and saves a booking', () {
      final Booking created = repository.createRequest(
        service: _service,
        address: '12 El Tayaran St',
        description: 'Sink leak',
      );

      expect(created.id, startsWith('SN-'));
      expect(repository.findById(created.id)?.description, 'Sink leak');
      expect(repository.findById('missing'), isNull);

      final Booking completed = created.withRating(5);
      repository.saveBooking(completed);
      expect(repository.findById(created.id)?.isCompleted, isTrue);
      expect(repository.findById(created.id)?.userRating, 5);
    });

    test('creates an inspection report when inspection is skipped', () {
      final Booking created = repository.createRequest(
        service: _service,
        address: '12 El Tayaran St',
        description: 'Sink leak',
        needsInspection: false,
      );
      expect(created.report, isNotNull);
      expect(created.report!.total, greaterThan(0));
    });
  });

  group('MockNotificationsRepository', () {
    test('loads, marks read and clears notifications', () async {
      final MockNotificationsRepository repository =
          MockNotificationsRepository(
        delay: Duration.zero,
        now: DateTime.utc(2026, 12, 4, 12),
      );

      final List<AppNotification> initial =
          await repository.fetchNotifications();
      expect(initial.length, 6);

      await repository.setRead('n1', isRead: true);
      final List<AppNotification> afterRead =
          await repository.fetchNotifications();
      expect(afterRead.firstWhere((n) => n.id == 'n1').isRead, isTrue);

      await repository.markAllAsRead();
      final List<AppNotification> allRead =
          await repository.fetchNotifications();
      expect(allRead.every((n) => n.isRead), isTrue);

      await repository.clearAll();
      expect(await repository.fetchNotifications(), isEmpty);
    });
  });

  group('MockChatRepository', () {
    final MockChatRepository repository = MockChatRepository.instance;

    test('opens a thread once and reuses it', () {
      final ChatThread first = repository.openOrCreateThread(
        technicianId: 'test-tech-a',
        technicianName: 'Test Tech',
        profession: 'Plumber',
      );
      final ChatThread second = repository.openOrCreateThread(
        technicianId: 'test-tech-a',
        technicianName: 'Test Tech',
        profession: 'Plumber',
      );

      expect(first.id, second.id);
      expect(first.messages.length, 1);
      expect(first.unreadCount, 0);
    });

    test('sends a message with a simulated reply and marks read', () {
      final ChatThread thread = repository.openOrCreateThread(
        technicianId: 'test-tech-b',
        technicianName: 'Test Tech B',
        profession: 'Electrician',
      );

      repository.sendMessage(thread.id, '  Need help  ');
      final ChatThread updated = repository
          .getThreads()
          .firstWhere((t) => t.id == thread.id);

      expect(updated.messages.length, 3);
      expect(updated.messages[1].senderIsMe, isTrue);
      expect(updated.messages[1].text, 'Need help');
      expect(updated.messages[2].senderIsMe, isFalse);
      expect(updated.unreadCount, 0);
    });
  });

  group('MockAuthRepository', () {
    final MockAuthRepository repository = MockAuthRepository.instance;

    test('logs in with the demo customer account', () async {
      final AppUser user = await repository.login(
        identifier: 'customer@san3a.app',
        password: 'Customer123',
      );
      expect(user.role, UserRole.customer);
      expect(user.email, 'customer@san3a.app');
    });

    test('rejects invalid credentials', () async {
      await expectLater(
        repository.login(
          identifier: 'customer@san3a.app',
          password: 'wrong-password',
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('rejects duplicate registration', () async {
      await expectLater(
        repository.register(
          const RegisterRequest(
            fullName: 'Ahmed Mohamed',
            email: 'customer@san3a.app',
            phone: '01012345678',
            password: 'Customer123',
            role: UserRole.customer,
          ),
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('registers a provider and records verification state', () async {
      final String suffix = DateTime.now().microsecondsSinceEpoch.toString();
      final AppUser user = await repository.register(
        RegisterRequest(
          fullName: 'New Provider',
          email: 'provider-$suffix@san3a.app',
          phone: '01512345678',
          password: 'Provider123',
          role: UserRole.provider,
          nationalId: '29504120102345',
          hasLiveVerification: false,
        ),
      );

      expect(user.role, UserRole.provider);
      expect(user.isVerified, isFalse);
      expect(user.nationalId, '29504120102345');
    });
  });
}
