import 'package:flutter/foundation.dart';
import '../models/request_model.dart';
import '../models/review_model.dart';
import '../models/rider_model.dart';
import '../models/service_model.dart';
import '../services/request_service.dart';

/// Manages the active booking draft, customer request history, scheduling,
/// tracking, cancellations, and reviews.
class RequestProvider extends ChangeNotifier {
  RequestProvider({required this._requestService}) {
    _requests.addAll(_requestService.getInitialSampleRequests());
  }

  final RequestService _requestService;

  final List<RequestModel> _requests = [];
  final List<ReviewModel> _reviews = [
    ReviewModel(
      id: 'REV-101',
      requestId: 'PBG-2026-1029',
      riderName: 'Marco Villanueva',
      serviceName: 'Package Delivery',
      rating: 5,
      comment: 'Very polite rider and delivered my parcel ahead of schedule!',
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
  ];

  final RequestDraft draft = RequestDraft();
  bool _isSubmitting = false;
  bool _isLoadingSlots = false;
  List<TimeSlotOption> _timeSlots = [];

  List<ServiceModel> get services => RequestService.availableServices;
  List<RequestModel> get requests => List.unmodifiable(_requests);

  /// Refreshes customer requests from the shared backend store.
  void refreshFromBackend() {
    _requests
      ..clear()
      ..addAll(_requestService.getInitialSampleRequests());
    notifyListeners();
  }
  List<ReviewModel> get reviews => List.unmodifiable(_reviews);
  bool get isSubmitting => _isSubmitting;
  bool get isLoadingSlots => _isLoadingSlots;
  List<TimeSlotOption> get timeSlots => List.unmodifiable(_timeSlots);

  RequestModel? get activeRequest {
    for (final req in _requests) {
      if (req.status == RequestStatus.pending || req.status.isOngoing) {
        return req;
      }
    }
    return null;
  }

  List<RequestModel> getByFilter(String filter) {
    switch (filter) {
      case 'Pending':
        return _requests
            .where((r) => r.status == RequestStatus.pending)
            .toList();
      case 'Ongoing':
        return _requests.where((r) => r.status.isOngoing).toList();
      case 'Completed':
        return _requests
            .where((r) => r.status == RequestStatus.completed)
            .toList();
      case 'Cancelled':
        return _requests
            .where((r) => r.status == RequestStatus.cancelled)
            .toList();
      default:
        return List.unmodifiable(_requests);
    }
  }

  RequestModel? getById(String id) {
    for (final r in _requests) {
      if (r.id == id) return r;
    }
    return null;
  }

  RiderModel? getRiderForRequest(RequestModel request) {
    if (!request.status.hasRider) return null;
    return _requestService.getRiderById(request.riderId);
  }

  RiderModel? getRiderById(String riderId) {
    return _requestService.getRiderById(riderId);
  }

  void startDeliveryDraft({String? serviceName}) {
    draft.reset();
    draft.type = RequestType.localDelivery;
    draft.serviceName = serviceName ?? 'Package Delivery';
    notifyListeners();
  }

  void startErrandDraft({String? serviceName}) {
    draft.reset();
    draft.type = RequestType.errandService;
    draft.serviceName = serviceName ?? 'Grocery Shopping';
    notifyListeners();
  }

  void updateDeliveryDetails({
    required String serviceName,
    required String pickupAddress,
    required String destinationAddress,
    required String recipientName,
    required String recipientContact,
    required String itemCategory,
    required String itemDescription,
    required PackageSize packageSize,
    String specialInstructions = '',
    String? imagePath,
  }) {
    draft.type = RequestType.localDelivery;
    draft.serviceName = serviceName;
    draft.pickupAddress = pickupAddress.trim();
    draft.destinationAddress = destinationAddress.trim();
    draft.recipientName = recipientName.trim();
    draft.recipientContact = recipientContact.trim();
    draft.itemCategory = itemCategory;
    draft.itemDescription = itemDescription.trim();
    draft.packageSize = packageSize;
    draft.specialInstructions = specialInstructions.trim();
    draft.imagePath = imagePath;
    notifyListeners();
  }

  void updateErrandDetails({
    required String serviceName,
    required String storeName,
    required String storeLocation,
    required String deliveryAddress,
    required String itemsList,
    double? estimatedBudget,
    String specialInstructions = '',
    String? imagePath,
  }) {
    draft.type = RequestType.errandService;
    draft.serviceName = serviceName;
    draft.storeName = storeName.trim();
    draft.pickupAddress = storeLocation.trim();
    draft.destinationAddress = deliveryAddress.trim();
    draft.itemsList = itemsList.trim();
    draft.estimatedBudget = estimatedBudget;
    draft.specialInstructions = specialInstructions.trim();
    draft.imagePath = imagePath;
    notifyListeners();
  }

  Future<void> loadTimeSlots(DateTime date) async {
    _isLoadingSlots = true;
    notifyListeners();
    _timeSlots = await _requestService.fetchAvailableTimeSlots(date);
    _isLoadingSlots = false;
    notifyListeners();
  }

  void setSchedule({required DateTime date, required String timeSlot}) {
    draft.scheduledDate = date;
    draft.scheduledTimeSlot = timeSlot;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    draft.paymentMethod = method;
    notifyListeners();
  }

  Future<RequestModel> submitDraft({
    required String customerName,
    required String customerPhone,
  }) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      final created = await _requestService.submitRequest(
        draft: draft,
        customerName: customerName,
        customerPhone: customerPhone,
      );
      _requests.insert(0, created);
      draft.reset();
      return created;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> cancelRequest(String requestId, String reason) async {
    await _requestService.cancelRequest(requestId, reason);
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx != -1) {
      _requests[idx] = _requests[idx].copyWith(
        status: RequestStatus.cancelled,
        cancellationReason: reason,
      );
      notifyListeners();
    }
  }

  Future<void> submitReview({
    required String requestId,
    required int rating,
    required String comment,
    String? reportedIssue,
  }) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;

    final req = _requests[idx];
    final rider = getRiderForRequest(req);
    final review = ReviewModel(
      id: 'REV-${DateTime.now().millisecondsSinceEpoch}',
      requestId: requestId,
      riderName: rider?.name ?? 'Assigned Rider',
      serviceName: req.serviceName,
      rating: rating,
      comment: comment.trim(),
      createdAt: DateTime.now(),
      reportedIssue: reportedIssue?.trim().isNotEmpty == true
          ? reportedIssue!.trim()
          : null,
    );

    await _requestService.submitReview(review);
    _reviews.insert(0, review);
    _requests[idx] = req.copyWith(hasReview: true);
    notifyListeners();
  }
}
