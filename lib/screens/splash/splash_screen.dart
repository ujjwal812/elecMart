import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/partner_provider.dart';
import '../../services/auth_storage.dart';

/// Modular, animated Splash Screen styled with the Sage & Forest Green theme.
/// Performs session validation & preloads initial partner/catalog data.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animCtrl;
  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initAndNavigate();
  }

  void _setupAnimations() {
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _scaleAnim = CurvedAnimation(
      parent: _animCtrl,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animCtrl,
      curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animCtrl,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
    ));

    _animCtrl.forward();
  }

  Future<void> _initAndNavigate() async {
    final startTime = DateTime.now();

    final authStorage = context.read<AuthStorage>();
    final partnerProvider = context.read<PartnerProvider>();

    bool isLoggedIn = false;
    try {
      final hasSession = await authStorage.hasSession;
      if (hasSession) {
        await partnerProvider.load();
        if (partnerProvider.partner != null) {
          isLoggedIn = true;
        }
      }
    } catch (_) {
      isLoggedIn = false;
    }

    // Ensure splash displays long enough for the smooth animation (min 2.2 seconds)
    final elapsed = DateTime.now().difference(startTime);
    final minDuration = const Duration(milliseconds: 2200);
    if (elapsed < minDuration) {
      await Future<void>.delayed(minDuration - elapsed);
    }

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.login);
    }
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.primary, // Deep Forest Charcoal (#242E25)
      body: Stack(
        alignment: Alignment.center,
        children: [
          // ── Background Ambient Glow Rings ─────────────────────────────────
          const _AmbientBackgroundGlow(),

          // ── Main Content (Logo + Brand Name) ──────────────────────────────
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),

                // Animated Logo Icon Badge
                ScaleTransition(
                  scale: _scaleAnim,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: const _LogoBadge(),
                  ),
                ),

                const SizedBox(height: 28),

                // Animated Brand Title & Tagline
                SlideTransition(
                  position: _slideAnim,
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'ELEC MART',
                              style: t.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.8,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryAction, // #8AAB8F
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Powered by ProPartner • Certified Experts',
                          style: t.bodyMedium?.copyWith(
                            color: AppColors.accent, // #D3E8D6
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // ── Loading Bar & Footer Version ──────────────────────────────
                FadeTransition(
                  opacity: _fadeAnim,
                  child: const Column(
                    children: [
                      _PulseLoadingBar(),
                      SizedBox(height: 16),
                      Text(
                        'v1.0.0 • 100% Encrypted Gateway',
                        style: TextStyle(
                          color: AppColors.textMuted, // #7C827C
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Frosted/Glow Hero Container holding the ELEC MART logo.
class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryAction.withValues(alpha: 0.35),
            blurRadius: 30,
            spreadRadius: 4,
            offset: const Offset(0, 8),
          ),
          const BoxShadow(
            color: Color(0x3D000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.8),
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.electric_bolt_rounded,
            size: 56,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

/// Ambient soft gradient glow rings behind logo.
class _AmbientBackgroundGlow extends StatelessWidget {
  const _AmbientBackgroundGlow();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -80,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryAction.withValues(alpha: 0.12),
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -100,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.accent.withValues(alpha: 0.08),
            ),
          ),
        ),
      ],
    );
  }
}

/// Minimalist animated pulse loading line.
class _PulseLoadingBar extends StatelessWidget {
  const _PulseLoadingBar();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      height: 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: LinearProgressIndicator(
          backgroundColor: AppColors.textMuted.withValues(alpha: 0.25),
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryAction),
        ),
      ),
    );
  }
}
