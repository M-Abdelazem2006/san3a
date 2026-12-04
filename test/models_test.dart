import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:san3a/data/models/account_models.dart';
import 'package:san3a/data/models/app_notification.dart';
import 'package:san3a/data/models/booking.dart';
import 'package:san3a/data/models/chat_models.dart';
import 'package:san3a/data/models/service_item.dart';
import 'package:san3a/data/models/technician.dart';

const HomeService _service = HomeService(
  id: 'plumbing',
  name: 'Plumbing',
  description: 'Leak detection and pipe repair.',
  icon: Icons.plumbing,
  minPrice: 200,
  maxPrice: 450,
);

Technician _technician({String name = 'Mahmoud Hassan'}) => Technician(
      id: 't1',
      name: name,
      categoryId: 'plumbing',
      profession: 'Plumber',
      rating: 4.9,
      reviewCount: 132,
      distanceKm: 1.2,
      inspectionFee: 100,
      isVerified: true,
      isAvailable: true,
    );

Booking _booking({
  String? provider,
  InspectionReport? report,
  QuoteDecision decision = QuoteDecision.pending,
  bool isCompleted = false,
  int? userRating,
}) =>
    Booking(
      id: 'SN-1024',
      service: _service,
      address: '12 El Tayaran St, Nasr City',
      schedule: 'Tomorrow, 11:00 AM',
      description: 'Kitchen sink is leaking.',
      provider: provider,
      report: report,
      decision: decision,
      isCompleted: isCompleted,
      userRating: userRating,
    );

void main() {
  group('HomeService', () {
    test('estimate renders the price range', () {
      expect(_service.estimate, '200–450 EGP');
    });
  });

  group('Technician', () {
    test('initials use the first letters of the first two names', () {
      expect(_technician().initials, 'MH');
      expect(_technician(name: 'Nourhan').initials, 'N');
      expect(_technician(name: '   ').initials, '');
    });
  });

  group('UserProfile', () {
    test('fullName trims and initials fall back to ?', () {
      const UserProfile profile = UserProfile(
        firstName: 'Ahmed',
        lastName: 'Mohamed',
        phone: '01012345678',
        email: 'customer@san3a.app',
      );
      expect(profile.fullName, 'Ahmed Mohamed');
      expect(profile.initials, 'AM');

      const UserProfile empty = UserProfile(
        firstName: '',
        lastName: '',
        phone: '',
        email: '',
      );
      expect(empty.fullName, '');
      expect(empty.initials, '?');
    });

    test('copyWith keeps untouched values', () {
      const UserProfile profile = UserProfile(
        firstName: 'Ahmed',
        lastName: 'Mohamed',
        phone: '01012345678',
        email: 'customer@san3a.app',
      );
      final UserProfile updated = profile.copyWith(phone: '01198765432');
      expect(updated.firstName, 'Ahmed');
      expect(updated.phone, '01198765432');
    });
  });

  group('InspectionReport', () {
    test('total sums labor and materials', () {
      const InspectionReport report = InspectionReport(
        findings: 'Replace connector',
        labor: 220,
        materials: 100,
      );
      expect(report.total, 320);
    });
  });

  group('Booking', () {
    test('status and progress advance with the workflow', () {
      final Booking submitted = _booking();
      expect(submitted.status, 'Request submitted');
      expect(submitted.progress, 0.15);

      final Booking assigned = _booking(provider: 'Mahmoud Hassan');
      expect(assigned.status, 'Technician assigned');
      expect(assigned.progress, 0.35);

      final Booking quoted = _booking(
        provider: 'Mahmoud Hassan',
        report: const InspectionReport(
          findings: 'Replace connector',
          labor: 220,
          materials: 100,
        ),
      );
      expect(quoted.status, 'Awaiting price approval');
      expect(quoted.progress, 0.55);

      final Booking approved = quoted.withDecision(QuoteDecision.approved);
      expect(approved.status, 'Price approved');
      expect(approved.progress, 0.75);

      final Booking completed = approved.withRating(5);
      expect(completed.status, 'Completed');
      expect(completed.progress, 1.0);
      expect(completed.userRating, 5);
      expect(completed.isCompleted, isTrue);
    });

    test('withDecision preserves the rest of the booking', () {
      final Booking original = _booking(
        provider: 'Mahmoud Hassan',
        report: const InspectionReport(
          findings: 'Replace connector',
          labor: 220,
          materials: 100,
        ),
      );
      final Booking declined = original.withDecision(QuoteDecision.declined);
      expect(declined.id, original.id);
      expect(declined.provider, original.provider);
      expect(declined.report?.total, 320);
      expect(declined.status, 'Price declined');
    });
  });

  group('AppNotification', () {
    test('copyWith only changes read state', () {
      final DateTime created = DateTime.utc(2026, 12, 4, 9);
      final AppNotification notification = AppNotification(
        id: 'n1',
        type: NotificationType.booking,
        title: 'Technician on the way',
        body: 'Arriving soon',
        createdAt: created,
      );
      final AppNotification read = notification.copyWith(isRead: true);
      expect(read.isRead, isTrue);
      expect(read.id, 'n1');
      expect(read.title, 'Technician on the way');
      expect(read.createdAt, created);
    });
  });

  group('ChatThread', () {
    test('lastMessage, initials and updatedAt use the latest message', () {
      final DateTime first = DateTime.utc(2026, 12, 4, 8);
      final DateTime last = DateTime.utc(2026, 12, 4, 9);
      final ChatThread thread = ChatThread(
        id: 'c1',
        technicianId: 't1',
        technicianName: 'Mahmoud Hassan',
        profession: 'Plumber',
        bookingId: 'SN-1024',
        unreadCount: 1,
        messages: <ChatMessage>[
          ChatMessage(
            id: 'm1',
            senderIsMe: true,
            text: 'Hello',
            sentAt: first,
          ),
          ChatMessage(
            id: 'm2',
            senderIsMe: false,
            text: 'On my way',
            sentAt: last,
          ),
        ],
      );
      expect(thread.lastMessage, 'On my way');
      expect(thread.initials, 'MH');
      expect(thread.updatedAt, last);
    });

    test('empty thread shows a friendly placeholder', () {
      final ChatThread thread = ChatThread(
        id: 'c2',
        technicianId: 't2',
        technicianName: 'Karim Adel',
        profession: 'Electrician',
        bookingId: 'New Inquiry',
        unreadCount: 0,
        messages: const <ChatMessage>[],
      );
      expect(thread.lastMessage, 'Start a conversation');
    });
  });
}
