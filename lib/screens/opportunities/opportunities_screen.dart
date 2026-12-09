import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_models.dart';
import '../../providers/app_data_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_pill.dart';
import 'widgets/send_bid_sheet.dart';

enum _LeadFilter { all, urgent, within5Km, within10Km, myBids }

/// Module 2: Live Opportunities & Smart Bidding with customer & issue photos.
class OpportunitiesScreen extends StatefulWidget {
  const OpportunitiesScreen({super.key});

  @override
  State<OpportunitiesScreen> createState() => _OpportunitiesScreenState();
}

class _OpportunitiesScreenState extends State<OpportunitiesScreen> {
  String _searchQuery = '';
  _LeadFilter _filter = _LeadFilter.all;
  RangeValues _budgetRange = const RangeValues(500, 15000);
  bool _showBudgetSlider = false;

  void _showBuyCreditsDialog(BuildContext context) {
    const packs = [
      (10, 199, 'Starter Pack'),
      (25, 399, 'Most Popular • Save 20%'),
      (60, 799, 'Pro Agency • Best Value'),
    ];
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Top Up Bid Credits'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Use Bid Credits to send instant quotations to verified nearby customers.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            for (final (credits, price, tag) in packs) ...[
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  context.read<AppDataProvider>().buyCredits(
                        credits: credits,
                        priceInr: price,
                      );
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('+$credits Bid Credits added to your wallet!')),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.chipBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.chipBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bolt_rounded, color: AppColors.primaryAction),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$credits Bid Credits',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              tag,
                              style: const TextStyle(fontSize: 11.5, color: AppColors.primary),
                            ),
                          ],
                        ),
                      ),
                      FilledButton.tonal(
                        style: FilledButton.styleFrom(minimumSize: const Size(68, 36)),
                        onPressed: () {
                          context.read<AppDataProvider>().buyCredits(
                                credits: credits,
                                priceInr: price,
                              );
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('+$credits Bid Credits added!')),
                          );
                        },
                        child: Text(Formatters.currency(price)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  List<LeadOpportunity> _applyFilters(List<LeadOpportunity> all) {
    final q = _searchQuery.trim().toLowerCase();
    return all.where((lead) {
      if (q.isNotEmpty) {
        final match = lead.title.toLowerCase().contains(q) ||
            lead.tradeCategory.toLowerCase().contains(q) ||
            lead.locality.toLowerCase().contains(q) ||
            lead.requirementNote.toLowerCase().contains(q);
        if (!match) return false;
      }
      if (lead.maxBudget < _budgetRange.start || lead.minBudget > _budgetRange.end) {
        return false;
      }
      return switch (_filter) {
        _LeadFilter.all => true,
        _LeadFilter.urgent => lead.isUrgent,
        _LeadFilter.within5Km => lead.distanceKm <= 5.0,
        _LeadFilter.within10Km => lead.distanceKm <= 10.0,
        _LeadFilter.myBids => lead.hasPlacedBid,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final filtered = _applyFilters(data.leads);

    return RefreshIndicator(
      color: AppColors.primaryAction,
      backgroundColor: AppColors.surface,
      onRefresh: data.refreshAll,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          // ── Bid Credits Wallet Banner ──────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(18),
              boxShadow: AppColors.cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data.bidCredits} Credits Remaining',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        '1 Credit per quotation • Instant customer chat',
                        style: TextStyle(color: Color(0xFFD3E8D6), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(0, 38),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  onPressed: () => _showBuyCreditsDialog(context),
                  child: const Text('Buy Credits'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Search & Budget Toggle Row ─────────────────────────────────
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search AC, Salon, Electrician, Locality...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Budget range filter',
                onPressed: () => setState(() => _showBudgetSlider = !_showBudgetSlider),
                icon: const Icon(Icons.tune_rounded),
              ),
            ],
          ),
          if (_showBudgetSlider) ...[
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Customer Budget Filter',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                      Text(
                        Formatters.budgetRange(_budgetRange.start, _budgetRange.end),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          color: AppColors.primaryAction,
                        ),
                      ),
                    ],
                  ),
                  RangeSlider(
                    values: _budgetRange,
                    min: 500,
                    max: 15000,
                    divisions: 29,
                    onChanged: (v) => setState(() => _budgetRange = v),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),

          // ── Quick Filter Chips ─────────────────────────────────────────
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (f, label) in [
                  (_LeadFilter.all, 'All (${data.leads.length})'),
                  (_LeadFilter.urgent, '🔥 Urgent'),
                  (_LeadFilter.within5Km, '< 5 km'),
                  (_LeadFilter.within10Km, '< 10 km'),
                  (_LeadFilter.myBids, '🔨 My Bids'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (filtered.isEmpty)
            EmptyState(
              icon: Icons.manage_search_rounded,
              title: 'No matching opportunities',
              message: 'Try widening your distance or budget filter.',
              actionLabel: 'Reset Filters',
              onAction: () => setState(() {
                _filter = _LeadFilter.all;
                _budgetRange = const RangeValues(500, 15000);
                _searchQuery = '';
              }),
            )
          else
            for (final lead in filtered) ...[
              _LeadOpportunityCard(lead: lead),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _LeadOpportunityCard extends StatelessWidget {
  const _LeadOpportunityCard({required this.lead});
  final LeadOpportunity lead;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AppNetworkImage(
                url: lead.coverImageUrl,
                width: double.infinity,
                height: 160,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                fallbackLabel: lead.tradeCategory,
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Row(
                  children: [
                    StatusPill(
                      label: lead.isUrgent ? 'Urgent' : 'Standard',
                      tone: lead.isUrgent ? PillTone.error : PillTone.primary,
                      icon: lead.isUrgent
                          ? Icons.local_fire_department_rounded
                          : Icons.verified_outlined,
                    ),
                    const SizedBox(width: 6),
                    StatusPill(label: lead.tradeCategory, tone: PillTone.neutral, dense: true),
                  ],
                ),
              ),
              Positioned(
                bottom: 10,
                left: 12,
                right: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.navy.withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Budget: ${Formatters.budgetRange(lead.minBudget, lead.maxBudget)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                    if (lead.attachmentUrls.length > 1)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.photo_library_outlined, size: 13, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              '${lead.attachmentUrls.length} Photos',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lead.title, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    UserPhotoAvatar(
                      name: lead.customerName,
                      imageUrl: lead.customerAvatarUrl,
                      radius: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${lead.customerName} • Posted ${Formatters.timeAgo(lead.postedAt)} • ${lead.bidsCount} Bids',
                        style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.chipBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.chipBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.place_rounded, size: 14, color: AppColors.primaryAction),
                      const SizedBox(width: 4),
                      Text(
                        '${lead.locality}, ${lead.city} • ${Formatters.distance(lead.distanceKm)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(lead.requirementNote, style: t.bodyMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final scope in lead.scopeItems)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.inputFill,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '✓ $scope',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (lead.hasPlacedBid)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.successBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Your Bid: ${Formatters.currency(lead.myBidAmount!)} — "${lead.myBidPitch}"',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF065F46),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: lead.hasPlacedBid
                      ? OutlinedButton.icon(
                          onPressed: () => showSendBidSheet(context, lead),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Revise Quotation'),
                        )
                      : FilledButton.icon(
                          onPressed: () => showSendBidSheet(context, lead),
                          icon: const Icon(Icons.bolt_rounded, size: 18),
                          label: const Text('Send Bid (Uses 1 Credit)'),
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
