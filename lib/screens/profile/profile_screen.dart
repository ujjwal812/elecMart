import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/trade_icons.dart';
import '../../models/partner.dart';
import '../../providers/partner_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/status_pill.dart';

/// Service Provider Full Profile Screen.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PartnerProvider>();
    final partner = provider.partner ?? MockData.demoPartner;
    final kycVerified = partner.kycStatus == KycStatus.verified;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Partner Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit Profile',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.register),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primaryAction,
        backgroundColor: AppColors.surface,
        onRefresh: () => context.read<PartnerProvider>().load(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            // ── Header Profile Card ───────────────────────────────────────
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: partner.isOnline ? AppColors.success : AppColors.offline,
                            width: 3,
                          ),
                        ),
                        child: UserPhotoAvatar(
                          name: partner.name,
                          imageUrl: partner.avatarUrl,
                          radius: 42,
                        ),
                      ),
                      Positioned(
                        right: 4,
                        bottom: 4,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColors.primaryAction,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(tradeIcon(partner.trade), size: 14, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    partner.businessName ?? partner.name,
                    textAlign: TextAlign.center,
                    style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (partner.businessName != null && partner.businessName != partner.name) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Owned by ${partner.name}',
                      style: t.bodyMedium?.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                  if (partner.bio != null && partner.bio!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      partner.bio!,
                      textAlign: TextAlign.center,
                      style: t.bodySmall?.copyWith(color: AppColors.textMuted, fontStyle: FontStyle.italic),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      StatusPill(
                        label: kycVerified ? 'KYC Verified' : 'Verification Pending',
                        tone: kycVerified ? PillTone.success : PillTone.warning,
                        icon: kycVerified ? Icons.verified_rounded : Icons.schedule_rounded,
                        dense: true,
                      ),
                      StatusPill(
                        label: '★ ${partner.rating.toStringAsFixed(1)} Rating',
                        tone: PillTone.primary,
                        dense: true,
                      ),
                      StatusPill(
                        label: partner.isOnline ? 'Online' : 'Offline',
                        tone: partner.isOnline ? PillTone.success : PillTone.neutral,
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ProfileMetric(
                        icon: Icons.category_rounded,
                        label: 'Primary Trade',
                        value: partner.trade,
                      ),
                      _ProfileMetric(
                        icon: Icons.work_history_rounded,
                        label: 'Experience',
                        value: '${partner.serviceRadiusKm} yrs',
                      ),
                      _ProfileMetric(
                        icon: Icons.location_on_rounded,
                        label: 'City',
                        value: partner.city.isNotEmpty ? partner.city : partner.locality,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Contact & Identity Details ────────────────────────────────
            Text('Contact & Identity', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
              child: Column(
                children: [
                  _InfoTile(
                    icon: Icons.person_outline_rounded,
                    label: 'Full Name',
                    value: partner.name,
                  ),
                  const Divider(height: 1),
                  _InfoTile(
                    icon: Icons.phone_android_rounded,
                    label: 'Mobile Number',
                    value: '+91 ${partner.phone}',
                  ),
                  const Divider(height: 1),
                  _InfoTile(
                    icon: Icons.email_outlined,
                    label: 'Email Address',
                    value: partner.email ?? 'test.vendor.api@elecmart.test',
                  ),
                  const Divider(height: 1),
                  _InfoTile(
                    icon: Icons.location_city_rounded,
                    label: 'City & Address',
                    value: partner.locationLabel,
                  ),
                  const Divider(height: 1),
                  _InfoTile(
                    icon: Icons.badge_outlined,
                    label: 'ID Proof Ref',
                    value: 'AADHAAR-123456',
                  ),
                ],
              ),
            ),
          const SizedBox(height: 18),

          // ── Account & Preferences ─────────────────────────────────────
          Text('Account & Preferences', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.edit_note_rounded,
                  title: 'Edit Business Profile',
                  subtitle: 'Update business name, trade category & radius',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.register),
                ),
                const Divider(height: 1, indent: 56),
                _MenuTile(
                  icon: Icons.verified_user_outlined,
                  title: 'KYC & Trust Documents',
                  subtitle: 'Aadhaar, PAN & Trade Certification',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.kyc),
                ),
                const Divider(height: 1, indent: 56),
                _MenuTile(
                  icon: Icons.policy_outlined,
                  title: 'Terms & Privacy Policy',
                  subtitle: 'Partner compliance, bidding & hygiene rules',
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.terms),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // ── Logout Button ─────────────────────────────────────────────
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              minimumSize: const Size(double.infinity, 48),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logged out successfully.')),
              );
              Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
            },
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ),
    );
  }
}

class _ProfileMetric extends StatelessWidget {
  const _ProfileMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryAction),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text(label, style: t.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.chipBackground,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primaryAction, size: 20),
      ),
      title: Text(title, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: t.bodySmall?.copyWith(fontSize: 11.5)),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      onTap: onTap,
    );
  }
}
