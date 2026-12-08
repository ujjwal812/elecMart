import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/trade_icons.dart';
import '../../../models/partner.dart';
import '../../../providers/partner_provider.dart';
import '../../../widgets/shimmer_loader.dart';

/// Persistent top bar: avatar + status ring + trade badge, greeting,
/// location, Online/Offline availability toggle, and Logout button.
class PartnerAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PartnerAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PartnerProvider>();
    final partner = provider.partner;

    return Material(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: preferredSize.height,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.divider)),
          ),
          child: partner == null
              ? const _AppBarSkeleton()
              : Row(
                  children: [
                    _PartnerAvatar(partner: partner),
                    const SizedBox(width: 10),
                    Expanded(child: _Greeting(partner: partner)),
                    const SizedBox(width: 6),
                    _OnlineTogglePill(
                      online: partner.isOnline,
                      syncing: provider.isSyncingAvailability,
                      onTap: () => _toggle(context),
                    ),
                    IconButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            const SnackBar(content: Text('Logged out successfully.')),
                          );
                        Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
                      },
                      icon: const Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
                      tooltip: 'Log Out',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.only(left: 6),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _toggle(BuildContext context) async {
    final provider = context.read<PartnerProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final error = await provider.toggleOnline();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(error ??
            (provider.isOnline
                ? "You're online — new leads will reach you."
                : "You're offline — you won't receive new leads.")),
        backgroundColor: error != null ? AppColors.error : AppColors.navy,
        duration: const Duration(seconds: 2),
      ));
  }
}

class _PartnerAvatar extends StatelessWidget {
  const _PartnerAvatar({required this.partner});
  final Partner partner;

  @override
  Widget build(BuildContext context) {
    final ringColor = partner.isOnline ? AppColors.success : AppColors.offline;
    return InkWell(
      borderRadius: BorderRadius.circular(25),
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
      child: Semantics(
        label: '${partner.name}, ${partner.isOnline ? 'online' : 'offline'}',
        child: SizedBox(
          width: 50,
          height: 50,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: ringColor, width: 2.5)),
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.chipBackground,
                  foregroundImage: partner.avatarUrl != null ? NetworkImage(partner.avatarUrl!) : null,
                  onForegroundImageError: partner.avatarUrl != null ? (_, _) {} : null,
                  child: Text(
                    partner.initials,
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ),
              Positioned(
                right: -3,
                bottom: -3,
                child: Container(
                  padding: const EdgeInsets.all(3.5),
                  decoration: BoxDecoration(
                    color: AppColors.primaryAction,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                  ),
                  child: Icon(tradeIcon(partner.trade), size: 11, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.partner});
  final Partner partner;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, ${partner.firstName} 👋',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            partner.trade,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.labelMedium?.copyWith(color: AppColors.primaryAction, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 1),
          Row(
            children: [
              const Icon(Icons.location_on_rounded, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 2),
              Flexible(
                child: Text(
                  partner.locationLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OnlineTogglePill extends StatelessWidget {
  const _OnlineTogglePill({required this.online, required this.syncing, required this.onTap});

  final bool online;
  final bool syncing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = online ? const Color(0xFF047857) : AppColors.textSecondary;
    final bg = online ? AppColors.successBg : AppColors.offlineBg;
    final border = online ? const Color(0xFFA7F3D0) : AppColors.divider;
    final knob = online ? AppColors.success : AppColors.offline;

    return Semantics(
      button: true,
      toggled: online,
      label: 'Availability',
      child: GestureDetector(
        onTap: syncing ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          height: 34,
          padding: const EdgeInsets.only(left: 4, right: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: knob, shape: BoxShape.circle),
                child: syncing
                    ? const Padding(
                        padding: EdgeInsets.all(6),
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Icon(online ? Icons.power_settings_new_rounded : Icons.power_off_rounded,
                        size: 15, color: Colors.white),
              ),
              const SizedBox(width: 6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Text(
                  online ? 'Online' : 'Offline',
                  key: ValueKey(online),
                  style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppBarSkeleton extends StatelessWidget {
  const _AppBarSkeleton();

  @override
  Widget build(BuildContext context) => const AppShimmer(
        child: Row(
          children: [
            ShimmerBox(height: 48, circle: true),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(width: 140, height: 14),
                  SizedBox(height: 6),
                  ShimmerBox(width: 100, height: 10),
                ],
              ),
            ),
            ShimmerBox(width: 88, height: 34, radius: 99),
          ],
        ),
      );
}
