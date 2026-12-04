import '../mock/mock_bookings_data.dart';
import '../models/booking.dart';
import '../models/service_item.dart';

/// Contract for service catalog, booking creation, and inspection quote decisions.
abstract interface class BookingRepository {
  List<HomeService> getServices();
  List<Booking> getBookings();
  Booking? findById(String id);
  Booking createRequest({
    required HomeService service,
    required String address,
    required String description,
    String schedule = 'Tomorrow, 11:00 AM',
    String? provider,
    bool needsInspection = true,
  });
  void saveBooking(Booking booking);
}

class MockBookingRepository implements BookingRepository {
  MockBookingRepository._();

  static final MockBookingRepository instance = MockBookingRepository._();

  final List<Booking> _bookings =
      List<Booking>.of(MockBookingsData.initialBookings);
  int _nextId = 1026;

  @override
  List<HomeService> getServices() => MockBookingsData.services;

  @override
  List<Booking> getBookings() => List<Booking>.unmodifiable(_bookings);

  @override
  Booking? findById(String id) {
    for (final Booking item in _bookings) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Booking createRequest({
    required HomeService service,
    required String address,
    required String description,
    String schedule = 'Tomorrow, 11:00 AM',
    String? provider,
    bool needsInspection = true,
  }) {
    final Booking booking = Booking(
      id: 'SN-${_nextId++}',
      service: service,
      address: address,
      schedule: schedule,
      description: description,
      provider: provider ?? 'Matched locally (Pending acceptance)',
      needsInspection: needsInspection,
      report: needsInspection
          ? null
          : InspectionReport(
              findings: 'Preliminary AI-estimated scope: $description',
              labor: service.minPrice,
              materials: ((service.maxPrice - service.minPrice) / 2).round(),
            ),
    );
    _bookings.insert(0, booking);
    return booking;
  }

  @override
  void saveBooking(Booking booking) {
    final int index =
        _bookings.indexWhere((Booking item) => item.id == booking.id);
    if (index != -1) {
      _bookings[index] = booking;
    } else {
      _bookings.insert(0, booking);
    }
  }
}
