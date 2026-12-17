import 'package:flutter/foundation.dart';
import '../models/address_model.dart';
import '../models/request_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

/// Manages customer profile editing, saved addresses, and default payment method.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({
    required this._authService,
    required this._storageService,
  });

  final AuthService _authService;
  final StorageService _storageService;

  bool _isSaving = false;
  PaymentMethod _defaultPaymentMethod = PaymentMethod.cashOnDelivery;
  final List<AddressModel> _addresses = [
    const AddressModel(
      id: 'ADDR-1',
      label: AddressLabel.home,
      fullAddress: '142 Mabini St., Brgy. San Isidro, Quezon City',
      landmark: 'Near San Isidro Barangay Hall (green gate)',
      isDefault: true,
    ),
    const AddressModel(
      id: 'ADDR-2',
      label: AddressLabel.work,
      fullAddress: '4F TechHub Bldg., Quezon Ave., Quezon City',
      landmark: 'Across MRT Quezon Ave. Station',
      isDefault: false,
    ),
  ];

  bool get isSaving => _isSaving;
  List<AddressModel> get addresses => List.unmodifiable(_addresses);
  PaymentMethod get defaultPaymentMethod => _defaultPaymentMethod;

  AddressModel? get defaultAddress {
    for (final addr in _addresses) {
      if (addr.isDefault) return addr;
    }
    return _addresses.isNotEmpty ? _addresses.first : null;
  }

  Future<void> loadPreferences() async {
    final storedAddresses = await _storageService.getAddresses();
    if (storedAddresses != null && storedAddresses.isNotEmpty) {
      _addresses
        ..clear()
        ..addAll(storedAddresses);
    }
    final storedPayment = await _storageService.getDefaultPaymentMethod();
    if (storedPayment != null) {
      _defaultPaymentMethod = PaymentMethod.values.firstWhere(
        (m) => m.name == storedPayment,
        orElse: () => PaymentMethod.cashOnDelivery,
      );
    }
    notifyListeners();
  }

  Future<UserModel> updateProfile(UserModel updatedUser) async {
    _isSaving = true;
    notifyListeners();
    try {
      return await _authService.updateProfile(updatedUser);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> changePassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    _isSaving = true;
    notifyListeners();
    try {
      await _authService.changePassword(
        email: email,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> addAddress({
    required AddressLabel label,
    required String fullAddress,
    String? landmark,
    bool setAsDefault = false,
  }) async {
    if (setAsDefault) {
      for (var i = 0; i < _addresses.length; i++) {
        _addresses[i] = _addresses[i].copyWith(isDefault: false);
      }
    }
    _addresses.add(
      AddressModel(
        id: 'ADDR-${DateTime.now().millisecondsSinceEpoch}',
        label: label,
        fullAddress: fullAddress.trim(),
        landmark: landmark?.trim().isNotEmpty == true ? landmark!.trim() : null,
        isDefault: setAsDefault || _addresses.isEmpty,
      ),
    );
    await _storageService.saveAddresses(_addresses);
    notifyListeners();
  }

  Future<void> updateAddress(AddressModel updated) async {
    final idx = _addresses.indexWhere((a) => a.id == updated.id);
    if (idx == -1) return;

    if (updated.isDefault) {
      for (var i = 0; i < _addresses.length; i++) {
        _addresses[i] = _addresses[i].copyWith(isDefault: false);
      }
    }
    _addresses[idx] = updated;
    await _storageService.saveAddresses(_addresses);
    notifyListeners();
  }

  Future<void> deleteAddress(String id) async {
    _addresses.removeWhere((a) => a.id == id);
    if (_addresses.isNotEmpty && !_addresses.any((a) => a.isDefault)) {
      _addresses[0] = _addresses[0].copyWith(isDefault: true);
    }
    await _storageService.saveAddresses(_addresses);
    notifyListeners();
  }

  Future<void> setDefaultAddress(String id) async {
    for (var i = 0; i < _addresses.length; i++) {
      _addresses[i] = _addresses[i].copyWith(
        isDefault: _addresses[i].id == id,
      );
    }
    await _storageService.saveAddresses(_addresses);
    notifyListeners();
  }

  Future<void> setDefaultPaymentMethod(PaymentMethod method) async {
    _defaultPaymentMethod = method;
    await _storageService.saveDefaultPaymentMethod(method.name);
    notifyListeners();
  }
}
