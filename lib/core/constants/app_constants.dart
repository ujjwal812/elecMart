/// Build-time environment selection.
///
/// Switch with: `flutter run --dart-define=ENV=staging`
enum AppEnvironment { dev, staging, production }

abstract final class AppConstants {
  static const String appName = 'ELEC MART Partner';
  static const String countryCode = '+91';
  static const int otpLength = 6;
  static const int mobileLength = 10;
  static const int otpResendSeconds = 30;

  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 30);

  static AppEnvironment get environment {
    const env = String.fromEnvironment('ENV', defaultValue: 'dev');
    return AppEnvironment.values.firstWhere(
      (e) => e.name == env,
      orElse: () => AppEnvironment.dev,
    );
  }

  static String get baseUrl => switch (environment) {
        AppEnvironment.dev => 'http://192.168.1.36:8000/',
        AppEnvironment.staging => 'https://staging-api.propartner.in/v1',
        AppEnvironment.production => 'https://api.propartner.in/v1',
      };
}

/// Centralised REST endpoints.
abstract final class ApiEndpoints {
  static const String vendorSignup = 'api/vendor/signup/';
  static const String sendOtp = 'api/auth/send-otp/';
  static const String otpLogin = 'api/auth/otp-login/';
  static const String verifyOtp = '/auth/otp/verify';
  static const String refreshToken = '/auth/refresh';
  static const String partnerProfile = 'api/provider/profile/';
  static const String updateProviderProfile = 'api/provider/profile/';
  static const String partnerAvailability = 'api/provider/availability/toggle/';
  static const String dashboard = '/partner/dashboard';
  static const String leads = '/leads';
  static const String bids = '/bids';
  static const String services = '/partner/services';
  static const String vendorServices = 'api/vendor/services/';
  static const String bookings = 'api/provider/bookings/';
  static const String wallet = '/partner/wallet';
  static const String transactions = '/partner/wallet/transactions';
  static const String kyc = '/partner/kyc';
}
