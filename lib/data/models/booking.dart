import 'service_item.dart';

/// Compact summary shown on HomeScreen's active booking card.
class HomeBookingSummary {
  const HomeBookingSummary({
    required this.bookingId,
    required this.service,
    required this.technicianName,
    required this.status,
    required this.progress,
  });

  final String bookingId;
  final String service;
  final String technicianName;
  final String status;

  /// From 0.0 (requested) to 1.0 (completed).
  final double progress;
}

enum QuoteDecision { pending, approved, declined }

class InspectionReport {
  const InspectionReport({
    required this.findings,
    required this.labor,
    required this.materials,
  });

  final String findings;
  final int labor;
  final int materials;

  int get total => labor + materials;
}

class Booking {
  const Booking({
    required this.id,
    required this.service,
    required this.address,
    required this.schedule,
    required this.description,
    this.provider,
    this.report,
    this.decision = QuoteDecision.pending,
    this.needsInspection = false,
    this.isCompleted = false,
    this.userRating,
  });

  final String id;
  final HomeService service;
  final String address;
  final String schedule;
  final String description;
  final String? provider;
  final InspectionReport? report;
  final QuoteDecision decision;
  final bool needsInspection;
  final bool isCompleted;
  final int? userRating;

  String get status {
    if (isCompleted) return 'Completed';
    if (decision == QuoteDecision.approved) return 'Price approved';
    if (decision == QuoteDecision.declined) return 'Price declined';
    if (report != null) return 'Awaiting price approval';
    if (needsInspection && provider != null) return 'Inspection scheduled';
    return provider == null ? 'Request submitted' : 'Technician assigned';
  }

  double get progress {
    if (isCompleted) return 1.0;
    if (decision == QuoteDecision.approved) return 0.75;
    if (report != null) return 0.55;
    if (provider != null) return 0.35;
    return 0.15;
  }

  Booking withDecision(QuoteDecision value) => Booking(
        id: id,
        service: service,
        address: address,
        schedule: schedule,
        description: description,
        provider: provider,
        report: report,
        decision: value,
        needsInspection: needsInspection,
        isCompleted: isCompleted,
        userRating: userRating,
      );

  Booking withRating(int stars) => Booking(
        id: id,
        service: service,
        address: address,
        schedule: schedule,
        description: description,
        provider: provider,
        report: report,
        decision: decision,
        needsInspection: needsInspection,
        isCompleted: true,
        userRating: stars,
      );
}
