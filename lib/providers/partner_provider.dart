import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../models/partner.dart';
import '../services/partner_repository.dart';

/// Holds the signed-in partner and the Online/Offline availability state.
class PartnerProvider extends ChangeNotifier {
  PartnerProvider(this._repo);

  final PartnerRepository _repo;

  Partner? _partner;
  bool _loading = false;
  bool _syncingAvailability = false;
  String? _error;

  Partner? get partner => _partner;
  bool get isLoading => _loading;
  bool get isSyncingAvailability => _syncingAvailability;
  bool get isOnline => _partner?.isOnline ?? false;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _partner = await _repo.fetchProfile();
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void updatePartnerLocal(Partner updated) {
    _partner = updated;
    notifyListeners();
  }

  Future<String?> signupVendor(Map<String, dynamic> vendorData) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _partner = await _repo.signupVendor(vendorData);
      return null;
    } on ApiException catch (e) {
      _error = e.message;
      return e.message;
    } catch (e) {
      _error = e.toString();
      return e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>?> sendOtp(String mobile) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _repo.sendOtp(mobile: mobile);
      return res;
    } on ApiException catch (e) {
      _error = e.message;
      rethrow;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> verifyOtpLogin({required String mobile, required String otp}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _partner = await _repo.verifyOtpLogin(mobile: mobile, otp: otp);
      return null;
    } on ApiException catch (e) {
      _error = e.message;
      return e.message;
    } catch (e) {
      _error = e.toString();
      return e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<String?> updateProviderProfile(
    Map<String, dynamic> profileData, {
    String? imagePath,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _partner = await _repo.updateProviderProfile(profileData, imagePath: imagePath);
      return null;
    } on ApiException catch (e) {
      _error = e.message;
      return e.message;
    } catch (e) {
      _error = e.toString();
      return e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Optimistically flips availability, then syncs with the backend.
  /// Rolls back and returns an error message if the sync fails.
  Future<String?> toggleOnline() async {
    final current = _partner;
    if (current == null || _syncingAvailability) return null;

    final target = !current.isOnline;
    _partner = current.copyWith(isOnline: target);
    _syncingAvailability = true;
    notifyListeners();

    try {
      await _repo.setAvailability(online: target);
      return null;
    } on ApiException catch (e) {
      _partner = _partner?.copyWith(isOnline: !target);
      return e.message;
    } finally {
      _syncingAvailability = false;
      notifyListeners();
    }
  }
}
