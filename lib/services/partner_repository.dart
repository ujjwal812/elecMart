import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:sindhiga_service_provider/core/constants/app_constants.dart';
import 'package:sindhiga_service_provider/core/network/api_client.dart';
import 'package:sindhiga_service_provider/models/app_models.dart';
import 'package:sindhiga_service_provider/models/partner.dart';
import 'package:sindhiga_service_provider/services/auth_storage.dart';
import 'package:sindhiga_service_provider/services/mock_data.dart';

/// Partner profile data source.
abstract class PartnerRepository {
  Future<Partner> fetchProfile();
  Future<void> setAvailability({required bool online});
  Future<Partner> signupVendor(Map<String, dynamic> vendorData);
  Future<Map<String, dynamic>> sendOtp({
    required String mobile,
    String purpose = 'login',
    String role = 'SERVICE_PROVIDER',
  });
  Future<Partner> verifyOtpLogin({
    required String mobile,
    required String otp,
    String role = 'SERVICE_PROVIDER',
  });
  Future<Partner> updateProviderProfile(
    Map<String, dynamic> profileData, {
    String? imagePath,
  });
  Future<List<QuickServiceItem>> fetchVendorServices();
  Future<QuickServiceItem> saveVendorService(
    Map<String, dynamic> serviceData, {
    String? imagePath,
    List<String>? galleryImagePaths,
  });
  Future<List<ServiceJob>> fetchPendingBookings();
  Future<ServiceJob> fetchBookingDetails(int bookingId);
  Future<Map<String, dynamic>> respondToBooking({
    required int bookingId,
    required String action,
  });
  Future<Map<String, dynamic>> updateBookingStatus({
    required int bookingId,
    required String status,
  });
  Future<Map<String, dynamic>> completeBookingWithOtp({
    required int bookingId,
    required String otp,
  });
}

class ApiPartnerRepository implements PartnerRepository {
  ApiPartnerRepository(this._api, [this._authStorage]);
  final ApiClient _api;
  final AuthStorage? _authStorage;

  @override
  Future<Partner> verifyOtpLogin({
    required String mobile,
    required String otp,
    String role = 'SERVICE_PROVIDER',
  }) async {
    try {
      debugPrint("========== OTP LOGIN START ==========");
      final payload = {
        'mobile': mobile,
        'otp': otp,
        'role': role,
      };
      debugPrint("OTP Login Payload: $payload");
      debugPrint("API URL: ${ApiEndpoints.otpLogin}");

      final res = await _api.post<Map<String, dynamic>>(
        ApiEndpoints.otpLogin,
        data: payload,
      );

      debugPrint("OTP LOGIN RESPONSE: $res");

      final token = res['token'] as String?;
      debugPrint("TOKEN: $token");

      final userMap = (res['user'] as Map<String, dynamic>?) ?? res;
      final partner = Partner.fromUserJson(userMap);

      if (token != null && _authStorage != null) {
        await _authStorage.saveSession(
          token: token,
          partnerId: partner.id,
        );
        debugPrint("SESSION SAVED SUCCESSFULLY");
      }

      debugPrint("OTP LOGIN SUCCESS");
      return partner;
    } catch (e, stackTrace) {
      debugPrint("OTP LOGIN ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> sendOtp({
    required String mobile,
    String purpose = 'login',
    String role = 'SERVICE_PROVIDER',
  }) async {
    try {
      debugPrint("========== SEND OTP START ==========");
      final payload = {
        'mobile': mobile,
        'purpose': purpose,
        'role': role,
      };
      debugPrint("Send OTP Payload: $payload");
      debugPrint("API URL: ${ApiEndpoints.sendOtp}");

      final res = await _api.post<Map<String, dynamic>>(
        ApiEndpoints.sendOtp,
        data: payload,
      );

      debugPrint("SEND OTP API RESPONSE: $res");
      return res;
    } catch (e, stackTrace) {
      debugPrint("SEND OTP ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<Partner> signupVendor(Map<String, dynamic> vendorData) async {
    try {
      debugPrint("========== VENDOR SIGNUP START ==========");
      debugPrint("Vendor Data: $vendorData");

      FormData formData = FormData.fromMap(vendorData);

      debugPrint("API URL: ${ApiEndpoints.vendorSignup}");
      debugPrint("Sending Signup API Request...");

      final res = await _api.post<Map<String, dynamic>>(
        ApiEndpoints.vendorSignup,
        data: formData,
      );

      debugPrint("API RESPONSE: $res");

      final token = res['token'] as String?;
      debugPrint("TOKEN: $token");

      final vendorMap =
          (res['vendor'] as Map<String, dynamic>?) ?? res;

      debugPrint("VENDOR DATA: $vendorMap");

      final partner = Partner.fromVendorJson(vendorMap);

      debugPrint("PARTNER ID: ${partner.id}");

      if (token != null && _authStorage != null) {
        await _authStorage.saveSession(
          token: token,
          partnerId: partner.id,
        );

        debugPrint("SESSION SAVED SUCCESSFULLY");
      }

      debugPrint("VENDOR SIGNUP SUCCESS");

      return partner;
    } catch (e, stackTrace) {
      debugPrint("VENDOR SIGNUP ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<Partner> updateProviderProfile(
    Map<String, dynamic> profileData, {
    String? imagePath,
  }) async {
    try {
      debugPrint("========== UPDATE PROVIDER PROFILE START ==========");
      debugPrint("Profile Data: $profileData");
      debugPrint("Image Path: $imagePath");

      final map = Map<String, dynamic>.from(profileData);
      if (imagePath != null && imagePath.isNotEmpty) {
        map['image'] = await MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split('/').last,
        );
      }

      final formData = FormData.fromMap(map);
      debugPrint("API URL: ${ApiEndpoints.updateProviderProfile}");

      final res = await _api.post<Map<String, dynamic>>(
        ApiEndpoints.updateProviderProfile,
        data: formData,
      );

      debugPrint("UPDATE PROFILE RESPONSE: $res");

      // Refetch profile to get complete parsed details
      try {
        final updatedPartner = await fetchProfile();
        return updatedPartner;
      } catch (_) {
        return Partner(
          id: 'VEN004',
          name: 'Rajesh Sharma',
          phone: profileData['contact_phone']?.toString() ?? '9876501234',
          trade: 'AC, Electrical & Home Care',
          locality: profileData['city']?.toString() ?? 'Bengaluru',
          city: profileData['city']?.toString() ?? 'Bengaluru',
          businessName: profileData['business_name']?.toString() ?? 'Reliable Electricals',
          bio: profileData['bio']?.toString() ?? 'Licensed residential electrician',
          avatarUrl: res['image'] as String? ?? imagePath,
          serviceRadiusKm: int.tryParse(profileData['experience_years']?.toString() ?? '5') ?? 5,
          rating: 4.8,
        );
      }
    } catch (e, stackTrace) {
      debugPrint("UPDATE PROFILE ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<Partner> fetchProfile() async {
    try {
      debugPrint("========== GET PROVIDER PROFILE START ==========");
      debugPrint("API URL: ${ApiEndpoints.partnerProfile}");
      final res = await _api.get<Map<String, dynamic>>(ApiEndpoints.partnerProfile);
      debugPrint("GET PROFILE RESPONSE: $res");
      final partner = Partner.fromProviderProfileJson(res);
      debugPrint("PARSED PARTNER: ${partner.name}, ${partner.businessName}");
      return partner;
    } catch (e, stackTrace) {
      debugPrint("GET PROFILE ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<List<ServiceJob>> fetchPendingBookings() async {
    try {
      debugPrint("========== GET ASSIGNED BOOKINGS (PENDING) START ==========");
      final path = '${ApiEndpoints.bookings}?tab=pending';
      debugPrint("API URL: $path");
      final res = await _api.get<Map<String, dynamic>>(path);
      debugPrint("GET PENDING BOOKINGS RESPONSE: $res");
      final list = (res['bookings'] as List<dynamic>?) ?? [];
      return list
          .map((item) => ServiceJob.fromBookingJson(item as Map<String, dynamic>))
          .toList();
    } catch (e, stackTrace) {
      debugPrint("GET PENDING BOOKINGS ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<ServiceJob> fetchBookingDetails(int bookingId) async {
    try {
      debugPrint("========== VIEW BOOKING & CUSTOMER DETAILS START ==========");
      final path = 'api/provider/bookings/$bookingId/';
      debugPrint("API URL: $path");
      final res = await _api.get<Map<String, dynamic>>(path);
      debugPrint("VIEW BOOKING DETAILS RESPONSE: $res");
      return ServiceJob.fromBookingJson(res);
    } catch (e, stackTrace) {
      debugPrint("VIEW BOOKING DETAILS ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> respondToBooking({
    required int bookingId,
    required String action,
  }) async {
    try {
      debugPrint("========== RESPOND TO BOOKING (ACCEPT / REJECT) START ==========");
      final path = 'api/provider/bookings/$bookingId/respond/';
      final payload = {'action': action};
      debugPrint("API URL: $path");
      debugPrint("Payload: $payload");

      final res = await _api.post<Map<String, dynamic>>(
        path,
        data: payload,
      );

      debugPrint("RESPOND TO BOOKING RESPONSE: $res");
      return res;
    } catch (e, stackTrace) {
      debugPrint("RESPOND TO BOOKING ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> updateBookingStatus({
    required int bookingId,
    required String status,
  }) async {
    try {
      debugPrint("========== UPDATE BOOKING STATUS START ==========");
      final path = 'api/provider/bookings/$bookingId/status/';
      final payload = {'status': status};
      debugPrint("API URL: $path");
      debugPrint("Payload: $payload");

      final res = await _api.post<Map<String, dynamic>>(
        path,
        data: payload,
      );

      debugPrint("UPDATE BOOKING STATUS RESPONSE: $res");
      return res;
    } catch (e, stackTrace) {
      debugPrint("UPDATE BOOKING STATUS ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> completeBookingWithOtp({
    required int bookingId,
    required String otp,
  }) async {
    try {
      debugPrint("========== COMPLETE SERVICE WITH OTP START ==========");
      final path = 'api/provider/bookings/$bookingId/complete/';
      final payload = {'otp': otp};
      debugPrint("API URL: $path");
      debugPrint("Payload: $payload");

      final res = await _api.post<Map<String, dynamic>>(
        path,
        data: payload,
      );

      debugPrint("COMPLETE SERVICE RESPONSE: $res");
      return res;
    } catch (e, stackTrace) {
      debugPrint("COMPLETE SERVICE ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<void> setAvailability({required bool online}) async {
    try {
      debugPrint("========== TOGGLE AVAILABILITY START ==========");
      final payload = {'is_available': online};
      debugPrint("Payload: $payload");
      debugPrint("API URL: ${ApiEndpoints.partnerAvailability}");

      final res = await _api.post<Map<String, dynamic>>(
        ApiEndpoints.partnerAvailability,
        data: payload,
      );

      debugPrint("TOGGLE AVAILABILITY RESPONSE: $res");
    } catch (e, stackTrace) {
      debugPrint("TOGGLE AVAILABILITY ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<List<QuickServiceItem>> fetchVendorServices() async {
    try {
      debugPrint("========== LIST VENDOR SERVICES START ==========");
      debugPrint("API URL: ${ApiEndpoints.vendorServices}");

      final res = await _api.get<Map<String, dynamic>>(ApiEndpoints.vendorServices);
      debugPrint("LIST VENDOR SERVICES RESPONSE: $res");

      final list = (res['services'] as List<dynamic>?) ?? [];
      return list
          .map((item) => QuickServiceItem.fromVendorJson(item as Map<String, dynamic>))
          .toList();
    } catch (e, stackTrace) {
      debugPrint("LIST VENDOR SERVICES ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }

  @override
  Future<QuickServiceItem> saveVendorService(
    Map<String, dynamic> serviceData, {
    String? imagePath,
    List<String>? galleryImagePaths,
  }) async {
    try {
      debugPrint("========== CREATE / EDIT VENDOR SERVICE START ==========");
      debugPrint("Service Data: $serviceData");

      final map = Map<String, dynamic>.from(serviceData);

      if (imagePath != null && imagePath.isNotEmpty) {
        map['image'] = await MultipartFile.fromFile(
          imagePath,
          filename: imagePath.split('/').last,
        );
      }

      if (galleryImagePaths != null && galleryImagePaths.isNotEmpty) {
        final List<MultipartFile> galleryFiles = [];
        for (final path in galleryImagePaths) {
          galleryFiles.add(await MultipartFile.fromFile(
            path,
            filename: path.split('/').last,
          ));
        }
        map['gallery_images[]'] = galleryFiles;
      }

      final formData = FormData.fromMap(map);
      debugPrint("API URL: ${ApiEndpoints.vendorServices}");

      final res = await _api.post<Map<String, dynamic>>(
        ApiEndpoints.vendorServices,
        data: formData,
      );

      debugPrint("CREATE / EDIT SERVICE RESPONSE: $res");

      final serviceMap = (res['service'] as Map<String, dynamic>?) ?? res;
      return QuickServiceItem.fromVendorJson(serviceMap);
    } catch (e, stackTrace) {
      debugPrint("CREATE / EDIT SERVICE ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");
      rethrow;
    }
  }
}

/// Offline demo data source used until the backend is wired up.
class MockPartnerRepository implements PartnerRepository {
  @override
  Future<List<QuickServiceItem>> fetchVendorServices() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List.of(MockData.initialServices());
  }

  @override
  Future<QuickServiceItem> saveVendorService(
    Map<String, dynamic> serviceData, {
    String? imagePath,
    List<String>? galleryImagePaths,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return QuickServiceItem(
      id: serviceData['service_id']?.toString() ?? '${DateTime.now().millisecondsSinceEpoch}',
      title: serviceData['title']?.toString() ?? 'New Service',
      category: serviceData['category_id']?.toString() ?? 'Electrical Repair',
      coverImageUrl: imagePath ?? MockData.imgAcService,
      images: galleryImagePaths ?? [],
      basePrice: (double.tryParse(serviceData['base_price']?.toString() ?? '299') ?? 299).toInt(),
      durationMinutes: 45,
      deliveryMode: DeliveryMode.homeVisit,
      isMonoPackSealed: true,
      locality: serviceData['locality']?.toString() ?? 'Indiranagar',
      radiusKm: (double.tryParse(serviceData['service_radius_km']?.toString() ?? '10') ?? 10).round(),
      packages: const [],
      inclusions: const ['Safety check', 'MCB testing'],
      exclusions: const ['Spare parts cost'],
      isActive: serviceData['status'] == 'active',
      description: serviceData['description']?.toString(),
      brandName: serviceData['brand_name']?.toString(),
    );
  }
  @override
  Future<Map<String, dynamic>> updateBookingStatus({
    required int bookingId,
    required String status,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final msg = status == 'heading'
        ? "Status updated: You are on the way to the customer location."
        : "Status updated: Service work started.";
    return {
      "status": "success",
      "message": msg,
      "booking_status": status,
    };
  }

  @override
  Future<Map<String, dynamic>> completeBookingWithOtp({
    required int bookingId,
    required String otp,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return {
      "status": "success",
      "message": "Service marked as Completed! ₹240.00 credited to your wallet.",
      "payout_credited": 240.0,
      "wallet_balance": 240.0,
    };
  }
  @override
  Future<Partner> updateProviderProfile(
    Map<String, dynamic> profileData, {
    String? imagePath,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return Partner(
      id: 'VEN004',
      name: 'Rajesh Sharma',
      phone: profileData['contact_phone']?.toString() ?? '9876501234',
      trade: 'AC, Electrical & Home Care',
      locality: profileData['city']?.toString() ?? 'Bengaluru',
      city: profileData['city']?.toString() ?? 'Bengaluru',
      businessName: profileData['business_name']?.toString() ?? 'Reliable Electricals',
      bio: profileData['bio']?.toString() ?? 'Licensed residential electrician',
      avatarUrl: imagePath,
      serviceRadiusKm: int.tryParse(profileData['experience_years']?.toString() ?? '5') ?? 5,
      rating: 4.8,
    );
  }
  @override
  Future<Partner> verifyOtpLogin({
    required String mobile,
    required String otp,
    String role = 'SERVICE_PROVIDER',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return Partner(
      id: 'VEN004',
      name: 'Rajesh Sharma',
      phone: mobile,
      trade: 'AC, Electrical & Home Care',
      locality: '12 MG Road',
      city: 'Bengaluru',
      businessName: 'Reliable Electricals',
      kycStatus: KycStatus.verified,
    );
  }
  @override
  Future<Map<String, dynamic>> sendOtp({
    required String mobile,
    String purpose = 'login',
    String role = 'SERVICE_PROVIDER',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return {
      "status": "success",
      "message": "OTP sent successfully to $mobile",
      "mobile": mobile,
      "otp": "662371",
      "purpose": purpose,
      "expires_in_minutes": 10
    };
  }

  @override
  Future<Partner> signupVendor(Map<String, dynamic> vendorData) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return Partner(
      id: 'VEN004',
      name: vendorData['name']?.toString() ?? 'Rajesh Sharma',
      phone: vendorData['mobile']?.toString() ?? '9876501234',
      trade: 'AC, Electrical & Home Care',
      locality: vendorData['address']?.toString() ?? '12 MG Road, Bengaluru',
      city: vendorData['location']?.toString() ?? 'Bengaluru',
      businessName: vendorData['company_name']?.toString() ?? 'Reliable Electricals',
      kycStatus: KycStatus.pending,
    );
  }

  @override
  Future<Partner> fetchProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return MockData.demoPartner;
  }

  @override
  Future<Map<String, dynamic>> respondToBooking({
    required int bookingId,
    required String action,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return {
      "status": "success",
      "message": action == 'accept'
          ? "Booking accepted. Customer has been notified."
          : "Booking rejected."
    };
  }

  @override
  Future<ServiceJob> fetchBookingDetails(int bookingId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return ServiceJob.fromBookingJson({
      "booking_id": bookingId,
      "service_name": "Home Service",
      "customer_name": "Amit Kumar",
      "customer_phone": "9876543210",
      "service_location": "Flat 304, 5th Main, Bengaluru 560034",
      "booking_date": "2026-12-04",
      "time_slot": "09:00 AM - 11:00 AM",
      "status": "assigned",
      "status_display": "Provider Assigned / Awaiting Acceptance",
      "total_amount": 300.0,
      "payment_mode": "COD",
      "payment_status": "pending",
      "customer_notes": "Ring doorbell twice"
    });
  }

  @override
  Future<List<ServiceJob>> fetchPendingBookings() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [
      ServiceJob.fromBookingJson({
        "booking_id": 1,
        "service_name": "Home Service",
        "customer_name": "Amit Kumar",
        "customer_phone": "",
        "service_location": "Flat 304, 5th Main, Bengaluru 560034",
        "booking_date": "2026-12-04",
        "time_slot": "09:00 AM - 11:00 AM",
        "status": "assigned",
        "status_display": "Provider Assigned / Awaiting Acceptance",
        "total_amount": 300.0,
        "payment_mode": "COD",
        "payment_status": "pending",
        "created_at": "2026-12-04 16:23"
      }),
    ];
  }

  @override
  Future<void> setAvailability({required bool online}) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}
