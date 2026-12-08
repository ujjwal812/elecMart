import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_models.dart';
import '../../providers/app_data_provider.dart';
import '../../providers/partner_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/status_pill.dart';
import '../auth/auth_onboarding_screens.dart';
import '../auth/kyc_verification_screen.dart';

enum _LedgerFilter { all, credits, debits }

/// Module 5: Profile & Wallet — Hero Blue Gradient Balance Card, Bank Card,
/// Partner Account & Onboarding links, and Transaction Audit Ledger.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  _LedgerFilter _filter = _LedgerFilter.all;

  void _openWithdrawSheet(BuildContext context, int maxBalance) {
    final ctrl = TextEditingController(text: maxBalance >= 5000 ? '5000' : '$maxBalance');
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Instant Bank Withdrawal',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Available: ${Formatters.currency(maxBalance)} • Zero IMPS/UPI payout fee',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Withdrawal Amount (₹)',
                prefixText: '₹ ',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final amt = int.tryParse(ctrl.text.trim()) ?? 0;
                  final ok = context.read<AppDataProvider>().withdrawToBank(amt);
                  Navigator.of(ctx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: ok ? AppColors.navy : AppColors.error,
                      content: Text(
                        ok
                            ? '${Formatters.currency(amt)} transferred to your verified bank account!'
                            : 'Enter an amount up to ${Formatters.currency(maxBalance)}.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.flash_on_rounded, size: 18),
                label: const Text('Transfer Now via IMPS'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openEditBankSheet(BuildContext context, BankAccountDetails bank) {
    final bankCtrl = TextEditingController(text: bank.bankName);
    final accCtrl = TextEditingController(text: bank.accountNumber);
    final ifscCtrl = TextEditingController(text: bank.ifscCode);
    final upiCtrl = TextEditingController(text: bank.upiId);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Update Bank / UPI Details', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: bankCtrl,
                decoration: const InputDecoration(labelText: 'Bank Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: accCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Account Number'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: ifscCtrl,
                decoration: const InputDecoration(labelText: 'IFSC Code'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: upiCtrl,
                decoration: const InputDecoration(labelText: 'UPI ID'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    context.read<AppDataProvider>().updateBankDetails(
                          BankAccountDetails(
                            bankName: bankCtrl.text.trim(),
                            accountHolder: bank.accountHolder,
                            accountNumber: accCtrl.text.trim(),
                            ifscCode: ifscCtrl.text.trim().toUpperCase(),
                            upiId: upiCtrl.text.trim(),
                          ),
                        );
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Payout bank & UPI details updated!')),
                    );
                  },
                  child: const Text('Save Payout Account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final partner = context.watch<PartnerProvider>().partner ?? MockData.demoPartner;
    final bank = data.bank;
    final t = Theme.of(context).textTheme;

    final txns = data.transactions.where((tx) {
      return switch (_filter) {
        _LedgerFilter.all => true,
        _LedgerFilter.credits => tx.type == LedgerType.credit,
        _LedgerFilter.debits => tx.type == LedgerType.debit,
      };
    }).toList();

    return RefreshIndicator(
      color: AppColors.primaryAction,
      backgroundColor: AppColors.surface,
      onRefresh: data.refreshAll,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          // ── Hero Blue Gradient Balance Card ────────────────────────────
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(22),
              boxShadow: AppColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Wallet Balance',
                      style: TextStyle(
                        color: Color(0xFFDBEAFE),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Icon(Icons.shield_rounded, color: Colors.white70, size: 20),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.currency(data.availableBalance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _HeroMetric(label: 'This Week', value: Formatters.currency(data.weekRevenue)),
                      _HeroMetric(label: 'This Month', value: Formatters.currency(data.monthRevenue)),
                      _HeroMetric(label: 'Lifetime', value: Formatters.currency(data.lifetimeRevenue)),
                      _HeroMetric(label: 'Pending', value: Formatters.currency(data.pendingClearance)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    onPressed: () => _openWithdrawSheet(context, data.availableBalance),
                    icon: const Icon(Icons.bolt_rounded),
                    label: const Text(
                      'Withdraw Funds to Bank',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Linked Bank Account Card ───────────────────────────────────
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppColors.chipBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.chipBorder),
                  ),
                  child: const Icon(Icons.account_balance_rounded, color: AppColors.primaryAction),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              '${bank.bankName} • ${Formatters.maskAccount(bank.accountNumber)}',
                              overflow: TextOverflow.ellipsis,
                              style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const StatusPill(
                            label: 'Verified',
                            tone: PillTone.success,
                            dense: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'IFSC: ${bank.ifscCode} • UPI: ${bank.upiId}',
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit Bank / UPI',
                  onPressed: () => _openEditBankSheet(context, bank),
                  icon: const Icon(Icons.edit_outlined, color: AppColors.primaryAction),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Partner Profile & Onboarding Hub ───────────────────────────
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UserPhotoAvatar(
                      name: partner.name,
                      imageUrl: partner.avatarUrl,
                      radius: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            partner.businessName ?? partner.name,
                            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            '${partner.name} • +91 ${partner.phone} • ${partner.serviceRadiusKm} km radius',
                            style: t.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.person_outline_rounded, size: 16),
                      label: const Text('Edit Profile'),
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.register),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.verified_user_outlined, size: 16),
                      label: const Text('KYC Documents'),
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.kyc),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.policy_outlined, size: 16),
                      label: const Text('Terms & Privacy'),
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.terms),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.phonelink_lock_rounded, size: 16),
                      label: const Text('OTP Login Flow'),
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Transaction Audit Ledger ───────────────────────────────────
          Text('Transaction Audit Ledger', style: t.titleMedium),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (f, label) in [
                  (_LedgerFilter.all, 'All (${data.transactions.length})'),
                  (_LedgerFilter.credits, 'Credits (Job Payouts)'),
                  (_LedgerFilter.debits, 'Debits (Bank Transfers)'),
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
          const SizedBox(height: 12),
          for (final tx in txns) ...[
            _TransactionTile(tx: tx),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFFDBEAFE), fontSize: 10.5),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx});
  final WalletTransaction tx;

  @override
  Widget build(BuildContext context) {
    final isCredit = tx.type == LedgerType.credit;
    final t = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: isCredit ? AppColors.successBg : AppColors.chipBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCredit ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 18,
              color: isCredit ? AppColors.success : AppColors.primaryAction,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.title, style: t.titleSmall?.copyWith(fontSize: 13.5)),
                const SizedBox(height: 2),
                Text(tx.subtitle, style: t.bodySmall),
                const SizedBox(height: 4),
                Text(
                  'Ref: ${tx.referenceNo}${tx.bookingId != null ? ' • ${tx.bookingId}' : ''} • ${Formatters.dateTime(tx.timestamp)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isCredit ? '+' : '-'} ${Formatters.currency(tx.amount)}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14.5,
                  color: isCredit ? AppColors.success : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              StatusPill(
                label: tx.statusLabel,
                tone: PillTone.success,
                dense: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
