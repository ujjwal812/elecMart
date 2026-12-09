import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_data_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/partner_provider.dart';
import 'screens/auth/auth_onboarding_screens.dart';
import 'screens/auth/kyc_verification_screen.dart';
import 'screens/main/main_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'services/auth_storage.dart';
import 'services/connectivity_service.dart';
import 'services/partner_repository.dart';

/// Use `--dart-define=USE_MOCK=true` to force mock repository.
const bool kUseMockData = bool.fromEnvironment('USE_MOCK', defaultValue: false);

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

abstract final class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const profile = '/profile';
  static const kyc = '/kyc';
  static const terms = '/terms';
}

class ProPartnerApp extends StatelessWidget {
  const ProPartnerApp({super.key, this.partnerRepository});

  /// Injectable for tests.
  final PartnerRepository? partnerRepository;

  static void _onUnauthenticated() {
    rootMessengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Your session has expired. Please log in again.')),
    );
    rootNavigatorKey.currentState?.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final authStorage = AuthStorage();
    final api = ApiClient(authStorage: authStorage, onUnauthenticated: _onUnauthenticated);
    final repo = partnerRepository ?? (kUseMockData ? MockPartnerRepository() : ApiPartnerRepository(api, authStorage));

    return MultiProvider(
      providers: [
        Provider<AuthStorage>.value(value: authStorage),
        Provider<ApiClient>.value(value: api),
        Provider<PartnerRepository>.value(value: repo),
        if (repo is ApiPartnerRepository)
          Provider<ApiPartnerRepository>.value(value: repo),
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => PartnerProvider(repo)),
        ChangeNotifierProvider(create: (_) => AppDataProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        themeMode: ThemeMode.light,
        navigatorKey: rootNavigatorKey,
        scaffoldMessengerKey: rootMessengerKey,
        initialRoute: AppRoutes.splash,
        routes: {
          AppRoutes.splash: (_) => const SplashScreen(),
          AppRoutes.login: (_) => const OtpLoginScreen(),
          AppRoutes.register: (_) => const PartnerRegistrationScreen(),
          AppRoutes.home: (_) => const MainScreen(),
          AppRoutes.profile: (_) => const ProfileScreen(),
          AppRoutes.kyc: (_) => const KycVerificationScreen(),
          AppRoutes.terms: (_) => const TermsPrivacyScreen(),
        },
      ),
    );
  }
}
