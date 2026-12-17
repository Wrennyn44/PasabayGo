import '../../core/constants/app_strings.dart';
import '../../services/api_client.dart';
import '../models/rider_profile_model.dart';

/// Manages Rider profile, availability, and vehicle updates.
class RiderService {
  RiderService({required this._apiClient});

  final ApiClient _apiClient;

  Future<RiderProfileModel> updateAvailability({
    required RiderProfileModel current,
    required RiderAvailability availability,
  }) async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.post(
        AppStrings.endpointRiderAvailability,
        body: {'availability': availability.name},
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return current.copyWith(availability: availability);
  }

  Future<RiderProfileModel> updateProfile({
    required RiderProfileModel current,
    required String fullName,
    required String email,
    required String phoneNumber,
    String? profileImagePath,
    bool clearProfileImage = false,
  }) async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.put(
        AppStrings.endpointRiderProfile,
        body: {
          'full_name': fullName,
          'email': email,
          'phone_number': phoneNumber,
        },
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return current.copyWith(
      fullName: fullName.trim(),
      email: email.trim(),
      phoneNumber: phoneNumber.trim(),
      profileImagePath: profileImagePath,
      clearProfileImage: clearProfileImage,
    );
  }

  Future<RiderProfileModel> submitVehicleForApproval({
    required RiderProfileModel current,
    required VehicleInfoModel vehicle,
  }) async {
    if (!ApiClient.useMockBackend) {
      await _apiClient.put(
        AppStrings.endpointRiderVehicle,
        body: vehicle.toJson(),
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return current.copyWith(
      vehicle: vehicle.copyWith(approvalStatus: 'Pending Admin Approval'),
    );
  }
}
