import 'package:flutter/foundation.dart';

import '../data/models/booking.dart';
import '../data/models/service_item.dart';
import '../data/repositories/booking_repository.dart';

class BookingsController extends ChangeNotifier {
  BookingsController._();

  static final BookingsController instance = BookingsController._();

  final BookingRepository _repository = MockBookingRepository.instance;

  List<HomeService> get services => _repository.getServices();
  List<Booking> get bookings => _repository.getBookings();

  Booking? findById(String id) => _repository.findById(id);

  Booking createRequest({
    required HomeService service,
    required String address,
    required String description,
    String schedule = 'Tomorrow, 11:00 AM',
    String? provider,
    bool needsInspection = true,
  }) {
    final Booking created = _repository.createRequest(
      service: service,
      address: address,
      description: description,
      schedule: schedule,
      provider: provider,
      needsInspection: needsInspection,
    );
    notifyListeners();
    return created;
  }

  void saveBooking(Booking booking) {
    _repository.saveBooking(booking);
    notifyListeners();
  }
}
