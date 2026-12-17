/// Assigned rider details returned by `/api/requests/{id}/rider/`.
class RiderModel {
  const RiderModel({
    required this.id,
    required this.name,
    required this.contactNumber,
    required this.vehicleType,
    this.plateNumber,
    required this.rating,
    required this.completedTasks,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String contactNumber;
  final String vehicleType;
  final String? plateNumber;
  final double rating;
  final int completedTasks;
  final String? avatarUrl;

  factory RiderModel.fromJson(Map<String, dynamic> json) {
    return RiderModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      contactNumber: json['contact_number'] as String? ?? '',
      vehicleType: json['vehicle_type'] as String? ?? 'Motorcycle',
      plateNumber: json['plate_number'] as String?,
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      completedTasks: json['completed_tasks'] as int? ?? 0,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact_number': contactNumber,
      'vehicle_type': vehicleType,
      'plate_number': plateNumber,
      'rating': rating,
      'completed_tasks': completedTasks,
      'avatar_url': avatarUrl,
    };
  }
}
