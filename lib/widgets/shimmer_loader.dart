import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../core/theme/app_colors.dart';

const _base = Color(0xFFE5F1E6);
const _highlight = Color(0xFFF2F7F3);

/// Mint-tinted shimmer wrapper.
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Shimmer.fromColors(baseColor: _base, highlightColor: _highlight, child: child);
}

/// Solid placeholder block to be used inside [AppShimmer].
class ShimmerBox extends StatelessWidget {
  const ShimmerBox({super.key, this.width, required this.height, this.radius = 10, this.circle = false});

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) => Container(
        width: circle ? height : width,
        height: height,
        decoration: BoxDecoration(
          color: _base,
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(radius),
        ),
      );
}

/// Generic card-list skeleton for feeds (leads, bookings, transactions).
class ShimmerCardList extends StatelessWidget {
  const ShimmerCardList({super.key, this.itemCount = 4});
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        itemCount: itemCount,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                ShimmerBox(height: 40, circle: true),
                SizedBox(width: 12),
                Expanded(child: ShimmerBox(height: 14)),
                SizedBox(width: 40),
                ShimmerBox(width: 60, height: 22, radius: 99),
              ]),
              SizedBox(height: 14),
              ShimmerBox(height: 12),
              SizedBox(height: 8),
              ShimmerBox(width: 180, height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
