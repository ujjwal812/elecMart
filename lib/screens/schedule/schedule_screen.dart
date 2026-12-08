import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_models.dart';
import '../../providers/app_data_provider.dart';
import '../../services/launcher_service.dart';
import '../../services/mock_data.dart';
import '../../services/partner_repository.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/status_pill.dart';

/// Module 4: Schedule & Active Jobs with horizontal date strip, chronological
/// timeline, Start/Completion OTP verification, Before/After photos & Invoice.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  late DateTime _selectedDate;
  late List<DateTime> _dates;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _selectedDate = today;
    _dates = [
      for (int offset = -1; offset <= 5; offset++) today.add(Duration(days: offset)),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppDataProvider>().loadPendingBookings(context.read<PartnerRepository>());
      }
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final dayJobs = data.jobsForDate(_selectedDate);
    final t = Theme.of(context).textTheme;

    return RefreshIndicator(
      color: AppColors.primaryAction,
      backgroundColor: AppColors.surface,
      onRefresh: () async {
        final repo = context.read<PartnerRepository>();
        await data.refreshAll();
        if (mounted) {
          await data.loadPendingBookings(repo);
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(_selectedDate),
                style: t.titleLarge,
              ),
              StatusPill(
                label: '${dayJobs.length} Bookings',
                tone: PillTone.primary,
                icon: Icons.event_available_rounded,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Horizontal Date Calendar Strip ─────────────────────────────
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _dates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final d = _dates[i];
                final selected = _sameDay(d, _selectedDate);
                final hasJobs = data.hasJobsOnDate(d);
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _selectedDate = d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 60,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primaryAction : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? AppColors.primaryAction : AppColors.divider,
                      ),
                      boxShadow: selected ? AppColors.cardShadow : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('EEE').format(d).toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: selected ? const Color(0xFFDBEAFE) : AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d.day}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: selected ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: !hasJobs
                                ? Colors.transparent
                                : (selected ? Colors.white : AppColors.primaryAction),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          if (dayJobs.isEmpty)
            const EmptyState(
              icon: Icons.event_busy_rounded,
              title: 'No bookings on this date',
              message: 'Select another highlighted day with a dot or bid on live leads.',
            )
          else
            for (final job in dayJobs) ...[
              _TimelineJobCard(job: job),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}

class _TimelineJobCard extends StatefulWidget {
  const _TimelineJobCard({required this.job});
  final ServiceJob job;

  @override
  State<_TimelineJobCard> createState() => _TimelineJobCardState();
}

class _TimelineJobCardState extends State<_TimelineJobCard> {
  final _otpCtrl = TextEditingController();

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _captureWorkPhoto({required bool isBefore}) async {
    final provider = context.read<AppDataProvider>();
    try {
      await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    } catch (_) {
      // Simulator / desktop fallback
    }
    provider.attachJobPhotos(
      jobId: widget.job.id,
      beforePhotoUrl: isBefore ? MockData.imgAcRepair2 : widget.job.beforePhotoUrl,
      afterPhotoUrl: !isBefore ? MockData.imgAcService : widget.job.afterPhotoUrl,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${isBefore ? 'Before' : 'After'} work photo attached!')),
    );
  }

  Future<void> _handleStatusUpdate(String status) async {
    final bookingId = int.tryParse(widget.job.id) ?? 1;
    final repo = context.read<PartnerRepository>();
    final data = context.read<AppDataProvider>();

    final msg = await data.updateBookingStatusApi(repo, bookingId: bookingId, status: status);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg ?? 'Status updated to $status')),
    );
  }

  Future<void> _handleOtpSubmit() async {
    final job = widget.job;
    final bookingId = int.tryParse(job.id) ?? 1;
    final repo = context.read<PartnerRepository>();
    final data = context.read<AppDataProvider>();
    final code = _otpCtrl.text.trim();

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the completion OTP.')),
      );
      return;
    }

    final msg = await data.completeBookingWithOtpApi(repo, bookingId: bookingId, otp: code);
    if (!mounted) return;
    _otpCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg ?? 'Service marked as Completed!')),
    );
  }

  void _showInvoiceSheet(BuildContext context, ServiceJob job) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Final Tax Invoice ${job.bookingCode}',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const StatusPill(
                  label: 'Paid & Settled',
                  tone: PillTone.success,
                  icon: Icons.verified_rounded,
                ),
              ],
            ),
            const SizedBox(height: 14),
            _InvoiceRow(label: 'Customer', value: job.customerName),
            _InvoiceRow(label: 'Service Package', value: job.packageName),
            _InvoiceRow(label: 'Service Gross Total', value: Formatters.currency(job.amount)),
            _InvoiceRow(
              label: 'Platform Convenience Fee (10%)',
              value: '- ${Formatters.currency(job.platformFee)}',
            ),
            const Divider(height: 22),
            _InvoiceRow(
              label: 'Net Partner Wallet Credit',
              value: Formatters.currency(job.netPartnerEarnings),
              bold: true,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBookingDetailsSheet(BuildContext context, ServiceJob initialJob) async {
    final bookingId = int.tryParse(initialJob.id) ?? 1;
    final repo = context.read<PartnerRepository>();
    final data = context.read<AppDataProvider>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return FutureBuilder<ServiceJob?>(
          future: data.loadBookingDetails(repo, bookingId),
          builder: (context, snapshot) {
            final job = snapshot.data ?? initialJob;
            final t = Theme.of(context).textTheme;

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Booking #${job.id}',
                        style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      StatusPill(
                        label: job.packageName,
                        tone: PillTone.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InvoiceRow(label: 'Service Name', value: job.serviceTitle),
                  _InvoiceRow(label: 'Customer Name', value: job.customerName),
                  _InvoiceRow(
                    label: 'Customer Phone',
                    value: job.customerPhone.isNotEmpty ? job.customerPhone : 'N/A',
                  ),
                  _InvoiceRow(label: 'Service Location', value: job.address),
                  _InvoiceRow(
                    label: 'Scheduled Date',
                    value: DateFormat('yyyy-MM-DD').format(job.scheduledAt),
                  ),
                  _InvoiceRow(label: 'Payment Mode', value: job.paymentMode),
                  _InvoiceRow(label: 'Payment Status', value: job.paymentStatus.toUpperCase()),
                  if (job.customerNotes != null && job.customerNotes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Customer Notes:', style: t.labelMedium),
                    const SizedBox(height: 4),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.chipBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.chipBorder),
                      ),
                      child: Text(
                        job.customerNotes!,
                        style: t.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                      ),
                    ),
                  ],
                  const Divider(height: 22),
                  _InvoiceRow(
                    label: 'Total Amount',
                    value: Formatters.currency(job.amount),
                    bold: true,
                  ),
                  const SizedBox(height: 16),
                  if (job.packageName.contains('Assigned') || job.packageName.contains('Awaiting')) ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.error,
                              side: const BorderSide(color: AppColors.error),
                            ),
                            onPressed: () async {
                              final msg = await data.respondToBooking(
                                repo,
                                bookingId: bookingId,
                                action: 'reject',
                              );
                              if (context.mounted) {
                                Navigator.of(ctx).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: AppColors.navy,
                                    content: Text(msg ?? 'Booking rejected.'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.close_rounded, size: 16),
                            label: const Text('Reject'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.success,
                            ),
                            onPressed: () async {
                              final msg = await data.respondToBooking(
                                repo,
                                bookingId: bookingId,
                                action: 'accept',
                              );
                              if (context.mounted) {
                                Navigator.of(ctx).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(msg ?? 'Booking accepted.'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.check_circle_rounded, size: 16),
                            label: const Text('Accept Booking'),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => LauncherService.call(job.customerPhone),
                            icon: const Icon(Icons.call_rounded, size: 16),
                            label: const Text('Call Customer'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () => Navigator.of(ctx).pop(),
                            icon: const Icon(Icons.check_rounded, size: 16),
                            label: const Text('Close'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final t = Theme.of(context).textTheme;
    final tone = switch (job.status) {
      JobLifecycleStatus.scheduled => PillTone.primary,
      JobLifecycleStatus.heading => PillTone.warning,
      JobLifecycleStatus.inProgress => PillTone.warning,
      JobLifecycleStatus.completed => PillTone.success,
    };

    return AppCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Time + Booking Code + Status Pill
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.chipBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.chipBorder),
                ),
                child: Text(
                  DateFormat('hh:mm a').format(job.scheduledAt),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                job.bookingCode,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
              const Spacer(),
              StatusPill(label: job.status.label, tone: tone),
              const SizedBox(width: 4),
              IconButton(
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
                icon: const Icon(Icons.info_outline_rounded, color: AppColors.primaryAction, size: 20),
                tooltip: 'View Booking Details',
                onPressed: () => _showBookingDetailsSheet(context, job),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Service Image + Customer Info
          Row(
            children: [
              AppNetworkImage(
                url: job.serviceImageUrl,
                width: 72,
                height: 72,
                borderRadius: BorderRadius.circular(14),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(job.serviceTitle, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text(job.packageName, style: t.bodySmall?.copyWith(color: AppColors.primaryAction)),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        UserPhotoAvatar(
                          name: job.customerName,
                          imageUrl: job.customerAvatarUrl,
                          radius: 11,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${job.customerName} • ${Formatters.currency(job.amount)}',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 16, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${job.address} (${Formatters.distance(job.distanceKm)})',
                  style: t.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Before / After Work Photos (for In Progress & Completed)
          if (job.status != JobLifecycleStatus.scheduled) ...[
            Row(
              children: [
                Expanded(
                  child: _WorkPhotoBox(
                    label: 'Before Work',
                    imageUrl: job.beforePhotoUrl,
                    onTap: job.status == JobLifecycleStatus.inProgress
                        ? () => _captureWorkPhoto(isBefore: true)
                        : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _WorkPhotoBox(
                    label: 'After Work',
                    imageUrl: job.afterPhotoUrl,
                    onTap: job.status == JobLifecycleStatus.inProgress
                        ? () => _captureWorkPhoto(isBefore: false)
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Lifecycle Action Row
          if (job.status == JobLifecycleStatus.completed)
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () => _showInvoiceSheet(context, job),
                icon: const Icon(Icons.receipt_long_rounded, size: 18),
                label: Text(
                  'View Final Invoice • Earned ${Formatters.currency(job.netPartnerEarnings)}',
                ),
              ),
            )
          else if (job.packageName.contains('Assigned') || job.packageName.contains('Awaiting')) ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: () async {
                      final bookingId = int.tryParse(job.id) ?? 1;
                      final repo = context.read<PartnerRepository>();
                      final msg = await context.read<AppDataProvider>().respondToBooking(
                            repo,
                            bookingId: bookingId,
                            action: 'reject',
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.navy,
                            content: Text(msg ?? 'Booking rejected.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.success,
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: () async {
                      final bookingId = int.tryParse(job.id) ?? 1;
                      final repo = context.read<PartnerRepository>();
                      final msg = await context.read<AppDataProvider>().respondToBooking(
                            repo,
                            bookingId: bookingId,
                            action: 'accept',
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(msg ?? 'Booking accepted.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.check_circle_rounded, size: 16),
                    label: const Text('Accept Booking'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ] else if (job.status == JobLifecycleStatus.scheduled) ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 42)),
                    onPressed: () => _handleStatusUpdate('heading'),
                    icon: const Icon(Icons.near_me_rounded, size: 16),
                    label: const Text('On The Way'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                    onPressed: () => _handleStatusUpdate('in_progress'),
                    icon: const Icon(Icons.play_arrow_rounded, size: 16),
                    label: const Text('Start Work'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ] else if (job.status == JobLifecycleStatus.heading) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 42)),
                onPressed: () => _handleStatusUpdate('in_progress'),
                icon: const Icon(Icons.build_rounded, size: 16),
                label: const Text('Arrived • Start Work'),
              ),
            ),
            const SizedBox(height: 10),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: TextField(
                      controller: _otpCtrl,
                      maxLength: 6,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        counterText: '',
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                        hintText: 'Enter OTP (Demo: 654321)',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 44,
                  child: FilledButton.icon(
                    onPressed: _handleOtpSubmit,
                    icon: const Icon(Icons.check_circle_rounded, size: 16),
                    label: const Text('Complete Service'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                    onPressed: () => LauncherService.call(job.customerPhone),
                    icon: const Icon(Icons.call_rounded, size: 16),
                    label: const Text('Call Customer'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 40)),
                    onPressed: () => LauncherService.navigateTo(lat: job.lat, lng: job.lng),
                    icon: const Icon(Icons.directions_rounded, size: 16),
                    label: const Text('Navigate'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _WorkPhotoBox extends StatelessWidget {
  const _WorkPhotoBox({required this.label, this.imageUrl, this.onTap});
  final String label;
  final String? imageUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        height: 82,
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: imageUrl != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(url: imageUrl!),
                  Positioned(
                    left: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_a_photo_outlined, size: 20, color: AppColors.primaryAction),
                  const SizedBox(height: 4),
                  Text(
                    'Upload $label',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({required this.label, required this.value, this.bold = false});
  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 15 : 13.5,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: bold ? AppColors.primary : AppColors.textPrimary,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
