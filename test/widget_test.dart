import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sindhiga_service_provider/app.dart';
import 'package:sindhiga_service_provider/core/network/api_exception.dart';
import 'package:sindhiga_service_provider/models/app_models.dart';
import 'package:sindhiga_service_provider/models/partner.dart';
import 'package:sindhiga_service_provider/services/mock_data.dart';
import 'package:sindhiga_service_provider/services/partner_repository.dart';

class _FakeRepo implements PartnerRepository {
  _FakeRepo({this.failSync = false});
  final bool failSync;

  @override
  Future<Partner> fetchProfile() async => MockData.demoPartner;

  @override
  Future<void> setAvailability({required bool online}) async {
    if (failSync) throw const ApiException('Sync failed');
  }

  @override
  Future<Partner> signupVendor(Map<String, dynamic> vendorData) async =>
      MockData.demoPartner;

  @override
  Future<Map<String, dynamic>> sendOtp({
    required String mobile,
    String purpose = 'login',
    String role = 'SERVICE_PROVIDER',
  }) async =>
      {'status': 'success', 'otp': '662371'};

  @override
  Future<Partner> verifyOtpLogin({
    required String mobile,
    required String otp,
    String role = 'SERVICE_PROVIDER',
  }) async =>
      MockData.demoPartner;

  @override
  Future<Partner> updateProviderProfile(
    Map<String, dynamic> profileData, {
    String? imagePath,
  }) async =>
      MockData.demoPartner;

  @override
  Future<List<QuickServiceItem>> fetchVendorServices() async =>
      MockData.initialServices();

  @override
  Future<QuickServiceItem> saveVendorService(
    Map<String, dynamic> serviceData, {
    String? imagePath,
    List<String>? galleryImagePaths,
  }) async =>
      MockData.initialServices().first;

  @override
  Future<List<ServiceJob>> fetchPendingBookings() async => MockData.initialJobs();

  @override
  Future<ServiceJob> fetchBookingDetails(int bookingId) async =>
      MockData.initialJobs().first;

  @override
  Future<Map<String, dynamic>> respondToBooking({
    required int bookingId,
    required String action,
  }) async =>
      {'status': 'success'};

  @override
  Future<Map<String, dynamic>> updateBookingStatus({
    required int bookingId,
    required String status,
  }) async =>
      {'status': 'success'};

  @override
  Future<Map<String, dynamic>> completeBookingWithOtp({
    required int bookingId,
    required String otp,
  }) async =>
      {'status': 'success', 'payout_credited': 240.0};
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'fake_test_token',
      'partner_id': 'PP-10234',
    });
  });

  testWidgets('shell renders dummy data across all 5 tabs', (tester) async {
    await tester.pumpWidget(ProPartnerApp(partnerRepository: _FakeRepo()));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Top bar & Home Dashboard dummy data
    expect(find.text('Hello, Rahul 👋'), findsOneWidget);
    expect(find.text('Morabadi, Ranchi'), findsOneWidget);
    expect(find.text('Performance Overview'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -320));
    await tester.pumpAndSettle();
    expect(find.text('Current Ongoing Job'), findsOneWidget);

    // Tab 2: Leads
    await tester.tap(find.byIcon(Icons.bolt_outlined));
    await tester.pumpAndSettle();
    expect(find.text('15 Credits Remaining'), findsOneWidget);

    // Tab 3: Services
    await tester.tap(find.byIcon(Icons.auto_awesome_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Foam-Jet Split AC Deep Service'), findsOneWidget);

    // Tab 4: Schedule
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bookings'), findsWidgets);

    // Tab 5: Wallet
    await tester.tap(find.byIcon(Icons.account_balance_wallet_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Available Wallet Balance'), findsOneWidget);
  });

  testWidgets('online toggle updates optimistically', (tester) async {
    await tester.pumpWidget(ProPartnerApp(partnerRepository: _FakeRepo()));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('Online'), findsOneWidget);
    await tester.tap(find.text('Online'));
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);
  });

  testWidgets('online toggle rolls back on sync failure', (tester) async {
    await tester.pumpWidget(ProPartnerApp(partnerRepository: _FakeRepo(failSync: true)));
    await tester.pumpAndSettle(const Duration(seconds: 3));

    await tester.tap(find.text('Online'));
    await tester.pumpAndSettle();
    expect(find.text('Online'), findsOneWidget);
    expect(find.text('Sync failed'), findsOneWidget);
  });
}
