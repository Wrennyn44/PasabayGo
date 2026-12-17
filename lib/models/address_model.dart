enum AddressLabel {
  home('Home'),
  work('Work'),
  other('Other');

  const AddressLabel(this.label);
  final String label;

  static AddressLabel fromString(String value) {
    return AddressLabel.values.firstWhere(
      (e) => e.name == value || e.label.toLowerCase() == value.toLowerCase(),
      orElse: () => AddressLabel.other,
    );
  }
}

/// Saved customer address for quick pickup/drop-off selection.
class AddressModel {
  const AddressModel({
    required this.id,
    required this.label,
    required this.fullAddress,
    this.landmark,
    this.isDefault = false,
  });

  final String id;
  final AddressLabel label;
  final String fullAddress;
  final String? landmark;
  final bool isDefault;

  AddressModel copyWith({
    String? id,
    AddressLabel? label,
    String? fullAddress,
    String? landmark,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      label: label ?? this.label,
      fullAddress: fullAddress ?? this.fullAddress,
      landmark: landmark ?? this.landmark,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id']?.toString() ?? '',
      label: AddressLabel.fromString(json['label'] as String? ?? 'other'),
      fullAddress: json['full_address'] as String? ?? '',
      landmark: json['landmark'] as String?,
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label.name,
      'full_address': fullAddress,
      'landmark': landmark,
      'is_default': isDefault,
    };
  }
}
