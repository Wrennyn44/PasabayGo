import 'package:flutter/material.dart';
import '../core/constants/app_strings.dart';
import '../models/request_model.dart';
import '../models/review_model.dart';
import '../models/rider_model.dart';
import '../models/service_model.dart';
import 'api_client.dart';
import 'shared_mock_backend.dart';

class TimeSlotOption {
  const TimeSlotOption({
    required this.id,
    required this.period,
    required this.label,
    required this.startHour,
    required this.isAvailable,
  });

  final String id;
  final String period; // Morning, Afternoon, Evening
  final String label;
  final int startHour;
  final bool isAvailable;
}

/// Manages services catalog, delivery/errand requests, scheduling, riders,
/// and reviews with mock data ready to swap for Django REST Framework calls.
class RequestService {
  RequestService({required this._apiClient});

  final ApiClient _apiClient;

  static const List<ServiceModel> availableServices = [
    ServiceModel(
      id: 'srv_pkg',
      name: 'Package Delivery',
      description: 'Send boxes, parcels, and gifts safely across town.',
      category: ServiceCategory.localDelivery,
      icon: Icons.inventory_2_rounded,
      baseFee: 75,
      isPopular: true,
    ),
    ServiceModel(
      id: 'srv_doc',
      name: 'Document Delivery',
      description: 'Fast, secure handling for contracts, IDs, and papers.',
      category: ServiceCategory.localDelivery,
      icon: Icons.description_rounded,
      baseFee: 65,
    ),
    ServiceModel(
      id: 'srv_groc_del',
      name: 'Grocery Delivery',
      description: 'Doorstep transport for pre-packed grocery bags.',
      category: ServiceCategory.localDelivery,
      icon: Icons.local_grocery_store_rounded,
      baseFee: 85,
    ),
    ServiceModel(
      id: 'srv_pickup_drop',
      name: 'Item Pickup and Drop-off',
      description: 'Point-to-point pickup from sellers or relatives.',
      category: ServiceCategory.localDelivery,
      icon: Icons.swap_horiz_rounded,
      baseFee: 75,
    ),
    ServiceModel(
      id: 'srv_err_groc',
      name: 'Grocery Shopping',
      description: 'Rider shops your grocery list from your preferred store.',
      category: ServiceCategory.errandService,
      icon: Icons.shopping_cart_rounded,
      baseFee: 95,
      isPopular: true,
    ),
    ServiceModel(
      id: 'srv_err_med',
      name: 'Medicine Pickup',
      description: 'Pick up prescriptions or OTC medicines at pharmacies.',
      category: ServiceCategory.errandService,
      icon: Icons.medication_rounded,
      baseFee: 85,
      isPopular: true,
    ),
    ServiceModel(
      id: 'srv_err_food',
      name: 'Food Pickup',
      description: 'Collect freshly cooked meals from local eateries.',
      category: ServiceCategory.errandService,
      icon: Icons.fastfood_rounded,
      baseFee: 80,
    ),
    ServiceModel(
      id: 'srv_err_bill',
      name: 'Bill Payment Assistance',
      description: 'Queue and settle utility or local bayad center bills.',
      category: ServiceCategory.errandService,
      icon: Icons.receipt_long_rounded,
      baseFee: 90,
    ),
    ServiceModel(
      id: 'srv_err_other',
      name: 'Other Personal Errands',
      description: 'Laundry drop-off, hardware runs, or custom tasks.',
      category: ServiceCategory.errandService,
      icon: Icons.task_alt_rounded,
      baseFee: 95,
    ),
  ];

  List<RequestModel> getInitialSampleRequests() {
    return List<RequestModel>.from(SharedMockBackend.instance.requests);
  }

  Future<List<TimeSlotOption>> fetchAvailableTimeSlots(DateTime date) async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.get(
        '${AppStrings.endpointSchedulesAvailable}?date=${date.toIso8601String()}',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final now = DateTime.now();
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;

    bool slotOpen(int startHour, {bool forceUnavailable = false}) {
      if (forceUnavailable) return false;
      if (isToday && startHour <= now.hour) return false;
      return true;
    }

    return [
      TimeSlotOption(
        id: 'm1',
        period: 'Morning',
        label: '08:00 AM - 10:00 AM',
        startHour: 8,
        isAvailable: slotOpen(8),
      ),
      TimeSlotOption(
        id: 'm2',
        period: 'Morning',
        label: '10:00 AM - 12:00 PM',
        startHour: 10,
        isAvailable: slotOpen(10, forceUnavailable: date.weekday == DateTime.sunday),
      ),
      TimeSlotOption(
        id: 'a1',
        period: 'Afternoon',
        label: '01:00 PM - 03:00 PM',
        startHour: 13,
        isAvailable: slotOpen(13),
      ),
      TimeSlotOption(
        id: 'a2',
        period: 'Afternoon',
        label: '03:00 PM - 05:00 PM',
        startHour: 15,
        isAvailable: slotOpen(15),
      ),
      TimeSlotOption(
        id: 'e1',
        period: 'Evening',
        label: '05:30 PM - 07:30 PM',
        startHour: 17,
        isAvailable: slotOpen(17),
      ),
      TimeSlotOption(
        id: 'e2',
        period: 'Evening',
        label: '07:30 PM - 09:00 PM',
        startHour: 19,
        isAvailable: slotOpen(19, forceUnavailable: true),
      ),
    ];
  }

  Future<RequestModel> submitRequest({
    required RequestDraft draft,
    required String customerName,
    required String customerPhone,
  }) async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.post(
        AppStrings.endpointRequests,
        body: {
          'type': draft.type.name,
          'service_name': draft.serviceName,
          'pickup_address': draft.pickupAddress,
          'destination_address': draft.destinationAddress,
          'scheduled_date': draft.scheduledDate?.toIso8601String(),
          'scheduled_time_slot': draft.scheduledTimeSlot,
          'payment_method': draft.paymentMethod.name,
        },
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final newId = SharedMockBackend.instance.nextRequestId();

    final created = RequestModel(
      id: newId,
      type: draft.type,
      serviceName: draft.serviceName,
      pickupAddress: draft.pickupAddress,
      destinationAddress: draft.destinationAddress,
      scheduledDate: draft.scheduledDate ?? DateTime.now(),
      scheduledTimeSlot: draft.scheduledTimeSlot ?? '01:00 PM - 03:00 PM',
      createdAt: DateTime.now(),
      status: RequestStatus.pending,
      deliveryFee: draft.baseDeliveryFee,
      serviceCharge: draft.additionalServiceCharge,
      totalEstimatedAmount: draft.totalEstimatedAmount,
      paymentMethod: draft.paymentMethod,
      customerName: customerName,
      customerPhone: customerPhone,
      recipientName:
          draft.type == RequestType.localDelivery ? draft.recipientName : null,
      recipientContact: draft.type == RequestType.localDelivery
          ? draft.recipientContact
          : null,
      itemCategory:
          draft.type == RequestType.localDelivery ? draft.itemCategory : null,
      itemDescription: draft.type == RequestType.localDelivery
          ? draft.itemDescription
          : null,
      packageSize:
          draft.type == RequestType.localDelivery ? draft.packageSize : null,
      storeName:
          draft.type == RequestType.errandService ? draft.storeName : null,
      itemsList:
          draft.type == RequestType.errandService ? draft.itemsList : null,
      estimatedBudget: draft.type == RequestType.errandService
          ? draft.estimatedBudget
          : null,
      specialInstructions: draft.specialInstructions.isNotEmpty
          ? draft.specialInstructions
          : null,
      imagePath: draft.imagePath,
    );
    SharedMockBackend.instance.requests.insert(0, created);
    return created;
  }

  Future<void> cancelRequest(String requestId, String reason) async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.post(
        '${AppStrings.endpointRequests}$requestId/cancel/',
        body: {'reason': reason},
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    SharedMockBackend.instance.updateRequestStatus(
      requestId: requestId,
      newStatus: RequestStatus.cancelled,
      cancellationReason: reason,
    );
  }

  RiderModel? getRiderById(String? riderId) {
    if (riderId == null) return null;
    return SharedMockBackend.instance.riders[riderId] ??
        SharedMockBackend.instance.riders.values.firstOrNull;
  }

  Future<void> submitReview(ReviewModel review) async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.post(AppStrings.endpointReviews, body: review.toJson());
    }
    await Future<void>.delayed(const Duration(milliseconds: 450));
    SharedMockBackend.instance.reviews.insert(0, review);
  }
}
