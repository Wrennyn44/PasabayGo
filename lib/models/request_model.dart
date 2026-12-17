enum RequestType {
  localDelivery('Local Delivery'),
  errandService('Errand Service');

  const RequestType(this.label);
  final String label;
}

enum PackageSize {
  small('Small', 0.0, 'Up to 3 kg (Documents, pouches)'),
  medium('Medium', 30.0, 'Up to 10 kg (Boxes, groceries)'),
  large('Large', 70.0, 'Up to 20 kg (Bulky parcels)');

  const PackageSize(this.label, this.additionalFee, this.subtitle);
  final String label;
  final double additionalFee;
  final String subtitle;
}

enum PaymentMethod {
  cashOnDelivery('Cash on Delivery', 'Pay the rider upon completion'),
  gcash('GCash', 'Pay via GCash e-wallet (integration ready)'),
  bankTransfer('Bank / Maya', 'Instant local e-wallet or bank transfer');

  const PaymentMethod(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

enum RequestStatus {
  pending('Pending'),
  underReview('Under Review'),
  approved('Approved'),
  riderAssigned('Rider Assigned'),
  riderAccepted('Rider Accepted'),
  inProgress('In Progress'),
  completed('Completed'),
  cancelled('Cancelled');

  const RequestStatus(this.label);
  final String label;

  bool get isOngoing =>
      this == underReview ||
      this == approved ||
      this == riderAssigned ||
      this == riderAccepted ||
      this == inProgress;

  bool get canCancel =>
      this == pending || this == underReview || this == approved;

  bool get hasRider =>
      this == riderAssigned ||
      this == riderAccepted ||
      this == inProgress ||
      this == completed;

  int get timelineStepIndex {
    switch (this) {
      case pending:
        return 0;
      case underReview:
        return 1;
      case approved:
        return 2;
      case riderAssigned:
        return 3;
      case riderAccepted:
        return 4;
      case inProgress:
        return 5;
      case completed:
        return 6;
      case cancelled:
        return -1;
    }
  }
}

/// Complete delivery or errand request model.
class RequestModel {
  const RequestModel({
    required this.id,
    required this.type,
    required this.serviceName,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.scheduledDate,
    required this.scheduledTimeSlot,
    required this.createdAt,
    required this.status,
    required this.deliveryFee,
    required this.serviceCharge,
    required this.totalEstimatedAmount,
    required this.paymentMethod,
    required this.customerName,
    required this.customerPhone,
    this.recipientName,
    this.recipientContact,
    this.itemCategory,
    this.itemDescription,
    this.packageSize,
    this.storeName,
    this.itemsList,
    this.estimatedBudget,
    this.specialInstructions,
    this.imagePath,
    this.riderId,
    this.cancellationReason,
    this.hasReview = false,
  });

  final String id;
  final RequestType type;
  final String serviceName;
  final String pickupAddress;
  final String destinationAddress;
  final DateTime scheduledDate;
  final String scheduledTimeSlot;
  final DateTime createdAt;
  final RequestStatus status;
  final double deliveryFee;
  final double serviceCharge;
  final double totalEstimatedAmount;
  final PaymentMethod paymentMethod;
  final String customerName;
  final String customerPhone;

  // Delivery-specific fields
  final String? recipientName;
  final String? recipientContact;
  final String? itemCategory;
  final String? itemDescription;
  final PackageSize? packageSize;

  // Errand-specific fields
  final String? storeName;
  final String? itemsList;
  final double? estimatedBudget;

  // Shared optional fields
  final String? specialInstructions;
  final String? imagePath;
  final String? riderId;
  final String? cancellationReason;
  final bool hasReview;

  RequestModel copyWith({
    RequestStatus? status,
    String? riderId,
    String? cancellationReason,
    bool? hasReview,
  }) {
    return RequestModel(
      id: id,
      type: type,
      serviceName: serviceName,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      scheduledDate: scheduledDate,
      scheduledTimeSlot: scheduledTimeSlot,
      createdAt: createdAt,
      status: status ?? this.status,
      deliveryFee: deliveryFee,
      serviceCharge: serviceCharge,
      totalEstimatedAmount: totalEstimatedAmount,
      paymentMethod: paymentMethod,
      customerName: customerName,
      customerPhone: customerPhone,
      recipientName: recipientName,
      recipientContact: recipientContact,
      itemCategory: itemCategory,
      itemDescription: itemDescription,
      packageSize: packageSize,
      storeName: storeName,
      itemsList: itemsList,
      estimatedBudget: estimatedBudget,
      specialInstructions: specialInstructions,
      imagePath: imagePath,
      riderId: riderId ?? this.riderId,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      hasReview: hasReview ?? this.hasReview,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'service_name': serviceName,
      'pickup_address': pickupAddress,
      'destination_address': destinationAddress,
      'scheduled_date': scheduledDate.toIso8601String(),
      'scheduled_time_slot': scheduledTimeSlot,
      'created_at': createdAt.toIso8601String(),
      'status': status.name,
      'delivery_fee': deliveryFee,
      'service_charge': serviceCharge,
      'total_estimated_amount': totalEstimatedAmount,
      'payment_method': paymentMethod.name,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'recipient_name': recipientName,
      'recipient_contact': recipientContact,
      'item_category': itemCategory,
      'item_description': itemDescription,
      'package_size': packageSize?.name,
      'store_name': storeName,
      'items_list': itemsList,
      'estimated_budget': estimatedBudget,
      'special_instructions': specialInstructions,
      'image_path': imagePath,
      'rider_id': riderId,
      'cancellation_reason': cancellationReason,
      'has_review': hasReview,
    };
  }
}

/// Mutable booking draft held in [RequestProvider] across booking, scheduling,
/// and checkout screens.
class RequestDraft {
  RequestType type = RequestType.localDelivery;
  String serviceName = 'Package Delivery';
  String pickupAddress = '';
  String destinationAddress = '';

  // Delivery fields
  String recipientName = '';
  String recipientContact = '';
  String itemCategory = 'Parcel / Box';
  String itemDescription = '';
  PackageSize packageSize = PackageSize.small;

  // Errand fields
  String storeName = '';
  String itemsList = '';
  double? estimatedBudget;

  // Shared fields
  String specialInstructions = '';
  String? imagePath;

  // Scheduling
  DateTime? scheduledDate;
  String? scheduledTimeSlot;

  // Checkout
  PaymentMethod paymentMethod = PaymentMethod.cashOnDelivery;

  double get baseDeliveryFee =>
      type == RequestType.localDelivery ? 75.0 : 95.0;

  double get additionalServiceCharge => type == RequestType.localDelivery
      ? packageSize.additionalFee
      : 25.0;

  double get totalEstimatedAmount =>
      baseDeliveryFee + additionalServiceCharge;

  void reset() {
    type = RequestType.localDelivery;
    serviceName = 'Package Delivery';
    pickupAddress = '';
    destinationAddress = '';
    recipientName = '';
    recipientContact = '';
    itemCategory = 'Parcel / Box';
    itemDescription = '';
    packageSize = PackageSize.small;
    storeName = '';
    itemsList = '';
    estimatedBudget = null;
    specialInstructions = '';
    imagePath = null;
    scheduledDate = null;
    scheduledTimeSlot = null;
    paymentMethod = PaymentMethod.cashOnDelivery;
  }
}
