class Technician {
  const Technician({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.profession,
    required this.rating,
    required this.reviewCount,
    required this.distanceKm,
    required this.inspectionFee,
    required this.isVerified,
    required this.isAvailable,
    this.area = 'Cairo',
    this.completedJobs = 85,
    this.bio =
        'Verified local craftsman with transparent pricing and on-time visits.',
  });

  final String id;
  final String name;
  final String categoryId;
  final String profession;
  final double rating;
  final int reviewCount;
  final double distanceKm;
  final int inspectionFee;
  final bool isVerified;
  final bool isAvailable;
  final String area;
  final int completedJobs;
  final String bio;

  String get initials => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .take(2)
      .map((String part) => part.substring(0, 1).toUpperCase())
      .join();
}
