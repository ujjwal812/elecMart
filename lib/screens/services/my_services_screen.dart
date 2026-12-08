import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/app_models.dart';
import '../../providers/app_data_provider.dart';
import '../../providers/navigation_provider.dart';
import '../../services/mock_data.dart';
import '../../services/partner_repository.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/status_pill.dart';

/// Module 3: Quick Services Catalog & Service Bookings with cover images,
/// Mono-Pack hygiene badge, package accordion, and "+ Add Quick Service" modal.
class MyServicesScreen extends StatefulWidget {
  const MyServicesScreen({super.key});

  @override
  State<MyServicesScreen> createState() => _MyServicesScreenState();
}

class _MyServicesScreenState extends State<MyServicesScreen> {
  int _segment = 0; // 0 = Services Catalog, 1 = Service Bookings

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final repo = context.read<PartnerRepository>();
    final appData = context.read<AppDataProvider>();
    await appData.loadVendorServices(repo);
  }

  void _openAddServiceModal(BuildContext context, {QuickServiceItem? serviceToEdit}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddQuickServiceSheet(serviceToEdit: serviceToEdit),
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final repo = context.watch<PartnerRepository>();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: _segment == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primaryAction,
              foregroundColor: Colors.white,
              onPressed: () => _openAddServiceModal(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'Add Quick Service',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            )
          : null,
      body: RefreshIndicator(
        color: AppColors.primaryAction,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          await data.loadVendorServices(repo);
          await data.refreshAll();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
          children: [
            SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 0,
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: Text('Services Catalog (${data.services.length})'),
                ),
                ButtonSegment(
                  value: 1,
                  icon: const Icon(Icons.bookmark_added_rounded, size: 18),
                  label: Text('Bookings (${data.jobs.length})'),
                ),
              ],
              selected: {_segment},
              onSelectionChanged: (s) => setState(() => _segment = s.first),
            ),
            const SizedBox(height: 16),
            if (_segment == 0)
              for (final svc in data.services) ...[
                _ServiceCatalogCard(
                  service: svc,
                  onEdit: () => _openAddServiceModal(context, serviceToEdit: svc),
                ),
                const SizedBox(height: 14),
              ]
            else
              for (final job in data.jobs) ...[
                _ServiceBookingTile(job: job),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}

class _ServiceCatalogCard extends StatelessWidget {
  const _ServiceCatalogCard({
    required this.service,
    this.onEdit,
  });
  final QuickServiceItem service;
  final VoidCallback? onEdit;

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
              ColorFiltered(
                colorFilter: service.isActive
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.multiply)
                    : const ColorFilter.mode(Colors.grey, BlendMode.saturation),
                child: AppNetworkImage(
                  url: service.coverImageUrl,
                  width: double.infinity,
                  height: 155,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  fallbackLabel: service.category,
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: StatusPill(
                  label: service.category,
                  tone: PillTone.primary,
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onEdit != null)
                      GestureDetector(
                        onTap: onEdit,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: AppColors.navy.withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.navy.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '★ ${service.rating} (${service.bookingsCount})',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        service.title,
                        style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Switch(
                      value: service.isActive,
                      onChanged: (_) =>
                          context.read<AppDataProvider>().toggleServiceActive(service.id),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (service.isMonoPackSealed)
                      const StatusPill(
                        label: '🔒 100% Sealed Mono-Pack',
                        tone: PillTone.success,
                        dense: true,
                      ),
                    StatusPill(
                      label: '🏠 ${service.deliveryMode.label}',
                      tone: PillTone.primary,
                      dense: true,
                    ),
                    StatusPill(
                      label: service.isActive ? 'Live in Catalog' : 'Paused',
                      tone: service.isActive ? PillTone.success : PillTone.neutral,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Customer price vs Vendor payout box
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.chipBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.chipBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Customer Base Price',
                            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                          Text(
                            Formatters.currency(service.basePrice),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      Container(width: 1, height: 28, color: AppColors.chipBorder),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Your Net Payout',
                            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                          ),
                          Text(
                            Formatters.currency(service.vendorPayout),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 16),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: Text(
                'View ${service.packages.length} Package Tiers & Inclusions',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryAction,
                ),
              ),
              children: [
                for (final pkg in service.packages)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pkg.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${pkg.durationMinutes} mins • ${pkg.description}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.currency(pkg.price),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final inc in service.inclusions)
                        StatusPill(label: '✓ $inc', tone: PillTone.success, dense: true),
                      for (final exc in service.exclusions)
                        StatusPill(label: '✕ $exc', tone: PillTone.neutral, dense: true),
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

class _ServiceBookingTile extends StatelessWidget {
  const _ServiceBookingTile({required this.job});
  final ServiceJob job;

  @override
  Widget build(BuildContext context) {
    final PillTone tone;
    if (job.status == JobLifecycleStatus.scheduled) {
      tone = PillTone.primary;
    } else if (job.status == JobLifecycleStatus.completed) {
      tone = PillTone.success;
    } else {
      tone = PillTone.warning;
    }

    return AppCard(
      onTap: () => context.read<NavigationProvider>().goTo(AppTab.schedule),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          AppNetworkImage(
            url: job.serviceImageUrl,
            width: 68,
            height: 68,
            borderRadius: BorderRadius.circular(14),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      job.bookingCode,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryAction,
                      ),
                    ),
                    const Spacer(),
                    StatusPill(label: job.status.label, tone: tone, dense: true),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  job.serviceTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                const SizedBox(height: 3),
                Text(
                  '${job.customerName} • ${Formatters.dateTime(job.scheduledAt)} • ${Formatters.currency(job.amount)}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddQuickServiceSheet extends StatefulWidget {
  const _AddQuickServiceSheet({this.serviceToEdit});
  final QuickServiceItem? serviceToEdit;

  @override
  State<_AddQuickServiceSheet> createState() => _AddQuickServiceSheetState();
}

class _AddQuickServiceSheetState extends State<_AddQuickServiceSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _basePriceCtrl;
  late final TextEditingController _premiumPriceCtrl;
  late final TextEditingController _localityCtrl;
  late final TextEditingController _inclusionsCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _tagsCtrl;

  late String _category;
  late DeliveryMode _deliveryMode;
  late bool _monoPack;
  late double _radiusKm;
  late String _selectedCoverUrl;
  String? _customImagePath;
  bool _isSaving = false;

  static const _categories = [
    'Electrical Repair',
    'AC Repair',
    'Salon & Beauty',
    'Electrician',
    'Plumber',
    'Cleaning',
    'Carpentry',
  ];

  @override
  void initState() {
    super.initState();
    final svc = widget.serviceToEdit;
    _titleCtrl = TextEditingController(text: svc?.title ?? '');
    _basePriceCtrl = TextEditingController(text: (svc?.basePrice ?? 299).toString());
    _premiumPriceCtrl = TextEditingController(text: ((svc?.basePrice ?? 299) * 2).toString());
    _localityCtrl = TextEditingController(text: svc?.locality ?? 'Indiranagar');
    _inclusionsCtrl = TextEditingController(
      text: svc?.inclusions.isNotEmpty == true
          ? svc!.inclusions.join(', ')
          : 'Safety check, MCB testing',
    );
    _descriptionCtrl = TextEditingController(
      text: svc?.description ?? 'Complete switchboard and MCB inspection & repair.',
    );
    _brandCtrl = TextEditingController(text: svc?.brandName ?? 'Havells');
    _tagsCtrl = TextEditingController(text: svc?.tags ?? 'switchboard, mcb');

    _category = svc?.category ?? 'Electrical Repair';
    _deliveryMode = svc?.deliveryMode ?? DeliveryMode.homeVisit;
    _monoPack = svc?.isMonoPackSealed ?? true;
    _radiusKm = (svc?.radiusKm ?? 10).toDouble();
    _selectedCoverUrl = (svc?.coverImageUrl.isNotEmpty == true)
        ? svc!.coverImageUrl
        : MockData.imgAcService;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _basePriceCtrl.dispose();
    _premiumPriceCtrl.dispose();
    _localityCtrl.dispose();
    _inclusionsCtrl.dispose();
    _descriptionCtrl.dispose();
    _brandCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCustomCover() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (!mounted || picked == null) return;
      setState(() {
        _customImagePath = picked.path;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Selected cover photo: ${picked.name}')),
      );
    } catch (_) {
      // Simulator / desktop fallback
    }
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final base = int.tryParse(_basePriceCtrl.text.trim()) ?? 299;
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a service title.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final inclusions = _inclusionsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final repo = context.read<PartnerRepository>();
    final appData = context.read<AppDataProvider>();

    final serviceData = <String, dynamic>{
      if (widget.serviceToEdit != null) 'action': 'edit_service',
      if (widget.serviceToEdit != null) 'service_id': widget.serviceToEdit!.id,
      'title': title,
      'category_id': widget.serviceToEdit?.categoryId ?? 2,
      'subcategory_id': widget.serviceToEdit?.subcategoryId ?? 4,
      'base_price': base.toStringAsFixed(2),
      'duration': '45 mins',
      'brand_name': _brandCtrl.text.trim().isNotEmpty ? _brandCtrl.text.trim() : 'Havells',
      'locality': _localityCtrl.text.trim().isNotEmpty ? _localityCtrl.text.trim() : 'Indiranagar',
      'service_radius_km': _radiusKm.round(),
      'tags': _tagsCtrl.text.trim().isNotEmpty ? _tagsCtrl.text.trim() : 'switchboard, mcb',
      'description': _descriptionCtrl.text.trim().isNotEmpty
          ? _descriptionCtrl.text.trim()
          : 'Complete inspection & repair.',
      'inclusions': inclusions.isEmpty ? ["Safety check", "MCB testing"] : inclusions,
      'exclusions': ["Spare parts cost"],
      'status': 'active',
    };

    final msg = await appData.saveVendorServiceApi(
      repo,
      serviceData,
      imagePath: _customImagePath,
    );

    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg ?? 'Service saved successfully.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    final t = Theme.of(context).textTheme;
    final isEditing = widget.serviceToEdit != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, inset + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isEditing ? 'Edit Vendor Service' : 'Add New Quick Service',
              style: t.titleLarge,
            ),
            const SizedBox(height: 12),
            Stack(
              children: [
                AppNetworkImage(
                  url: _selectedCoverUrl,
                  width: double.infinity,
                  height: 130,
                  borderRadius: BorderRadius.circular(16),
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 36)),
                    onPressed: _pickCustomCover,
                    icon: const Icon(Icons.add_a_photo_rounded, size: 16),
                    label: Text(_customImagePath != null ? 'Photo Chosen' : 'Photo Picker'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: MockData.presetServiceCovers.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final (label, url) = MockData.presetServiceCovers[i];
                  return ChoiceChip(
                    label: Text(label),
                    selected: _selectedCoverUrl == url,
                    onSelected: (_) => setState(() => _selectedCoverUrl = url),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Service Title',
                hintText: 'e.g. Switchboard & MCB Repair',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Complete switchboard and MCB inspection & repair.',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _brandCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Brand Name',
                      hintText: 'e.g. Havells',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _tagsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tags',
                      hintText: 'switchboard, mcb',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Trade Category'),
              items: [
                for (final c in _categories) DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 12),
            Text('Delivery Mode', style: t.labelLarge),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final mode in DeliveryMode.values)
                  ChoiceChip(
                    label: Text(mode.label),
                    selected: _deliveryMode == mode,
                    onSelected: (_) => setState(() => _deliveryMode = mode),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                '🔒 100% Sealed Mono-Pack Guarantee',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              subtitle: const Text('Single-dose hygiene packs opened in front of client'),
              value: _monoPack,
              onChanged: (v) => setState(() => _monoPack = v),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _basePriceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Base Price (₹)',
                      prefixText: '₹ ',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _localityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Locality',
                      hintText: 'Indiranagar',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _inclusionsCtrl,
              decoration: const InputDecoration(
                labelText: 'Inclusions (comma-separated)',
                hintText: 'Safety check, MCB testing',
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Service Coverage Radius', style: t.labelLarge),
                Text(
                  '${_radiusKm.round()} km',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryAction,
                  ),
                ),
              ],
            ),
            Slider(
              value: _radiusKm,
              min: 3,
              max: 25,
              divisions: 22,
              onChanged: (v) => setState(() => _radiusKm = v),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Icon(isEditing ? Icons.save_rounded : Icons.publish_rounded),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : (isEditing ? 'Save Changes' : 'Publish Quick Service'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
