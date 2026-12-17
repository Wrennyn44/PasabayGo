import 'package:flutter/material.dart';

enum ServiceCategory {
  localDelivery('Local Delivery'),
  errandService('Errand Service');

  const ServiceCategory(this.label);
  final String label;
}

/// Represents a selectable delivery or errand service.
class ServiceModel {
  const ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    required this.baseFee,
    this.isPopular = false,
  });

  final String id;
  final String name;
  final String description;
  final ServiceCategory category;
  final IconData icon;
  final double baseFee;
  final bool isPopular;
}
