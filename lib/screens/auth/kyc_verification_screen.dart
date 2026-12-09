import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/app_models.dart';
import '../../providers/app_data_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/status_pill.dart';

/// KYC Document Verification screen with document previews & Photo Picker upload.
class KycVerificationScreen extends StatelessWidget {
  const KycVerificationScreen({super.key});

  Future<void> _reuploadDoc(BuildContext context, KycDocumentItem doc) async {
    final picker = ImagePicker();
    try {
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (!context.mounted) return;
      if (picked != null) {
        context.read<AppDataProvider>().updateKycDoc(
              doc.id,
              previewImageUrl: MockData.imgCertificate,
              status: 'Pending',
            );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${doc.title} uploaded (${picked.name}) • Under review')),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      context.read<AppDataProvider>().updateKycDoc(doc.id, status: 'Verified');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sample document refreshed for ${doc.title}.')),
      );
    }
  }

  PillTone _toneFor(String status) => switch (status) {
        'Verified' => PillTone.success,
        'Rejected' => PillTone.error,
        _ => PillTone.warning,
      };

  @override
  Widget build(BuildContext context) {
    final docs = context.watch<AppDataProvider>().kycDocs;
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('KYC & Trust Verification')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 30),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ProPartner Verified Shield',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Verified partners win 2.4× more customer bookings and unlock instant zero-fee payouts.',
                        style: TextStyle(color: Color(0xFFD3E8D6), fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Submitted Documents', style: t.titleMedium),
          const SizedBox(height: 10),
          for (final doc in docs) ...[
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(doc.title, style: t.titleSmall),
                            const SizedBox(height: 2),
                            Text(doc.subtitle, style: t.bodySmall),
                          ],
                        ),
                      ),
                      StatusPill(
                        label: doc.status,
                        tone: _toneFor(doc.status),
                        icon: doc.status == 'Verified'
                            ? Icons.check_circle_rounded
                            : Icons.schedule_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppNetworkImage(
                    url: doc.previewImageUrl,
                    width: double.infinity,
                    height: 145,
                    borderRadius: BorderRadius.circular(14),
                    fallbackIcon: Icons.badge_outlined,
                    fallbackLabel: doc.docNumber,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ref: ${doc.docNumber}',
                        style: t.labelSmall?.copyWith(color: AppColors.textMuted),
                      ),
                      TextButton.icon(
                        onPressed: () => _reuploadDoc(context, doc),
                        icon: const Icon(Icons.upload_file_rounded, size: 18),
                        label: const Text('Replace Photo'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
