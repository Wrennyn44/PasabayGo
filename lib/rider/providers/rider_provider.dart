import 'package:flutter/foundation.dart';
import '../models/rider_profile_model.dart';
import '../services/rider_service.dart';

/// Manages Rider availability status, profile edits, and vehicle approval submissions.
class RiderProvider extends ChangeNotifier {
  RiderProvider({required this._riderService});

  final RiderService _riderService;
  bool _isSaving = false;

  bool get isSaving => _isSaving;

  Future<RiderProfileModel> updateAvailability({
    required RiderProfileModel current,
    required RiderAvailability availability,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      return await _riderService.updateAvailability(
        current: current,
        availability: availability,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<RiderProfileModel> updateProfile({
    required RiderProfileModel current,
    required String fullName,
    required String email,
    required String phoneNumber,
    String? profileImagePath,
    bool clearProfileImage = false,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      return await _riderService.updateProfile(
        current: current,
        fullName: fullName,
        email: email,
        phoneNumber: phoneNumber,
        profileImagePath: profileImagePath,
        clearProfileImage: clearProfileImage,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<RiderProfileModel> submitVehicleForApproval({
    required RiderProfileModel current,
    required VehicleInfoModel vehicle,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      return await _riderService.submitVehicleForApproval(
        current: current,
        vehicle: vehicle,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
