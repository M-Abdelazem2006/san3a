import '../mock/mock_home_data.dart';
import '../models/home_data.dart';
import '../models/technician.dart';

/// Contract the UI depends on; an API implementation can replace MockHomeRepository.
abstract interface class HomeRepository {
  Future<HomeData> fetchHome();

  Technician? findTechnicianById(String id);
}

class MockHomeRepository implements HomeRepository {
  const MockHomeRepository({this.delay = const Duration(milliseconds: 500)});

  final Duration delay;

  @override
  Future<HomeData> fetchHome() =>
      Future<HomeData>.delayed(delay, () => MockHomeData.data);

  @override
  Technician? findTechnicianById(String id) {
    for (final Technician tech in MockHomeData.technicians) {
      if (tech.id == id) return tech;
    }
    return null;
  }
}
