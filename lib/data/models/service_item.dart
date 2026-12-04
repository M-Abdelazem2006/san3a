import 'package:flutter/material.dart';

class HomeService {
  const HomeService({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.minPrice,
    required this.maxPrice,
    this.categoryId = 'plumbing',
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final int minPrice;
  final int maxPrice;
  final String categoryId;

  String get estimate => '$minPrice–$maxPrice EGP';
}
