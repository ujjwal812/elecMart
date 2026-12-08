// Domain models for Dashboard, Leads, Quick Services, Schedule & Wallet.

class DashboardStats {
  const DashboardStats({
    required this.totalBidsPlaced,
    required this.activeJobs,
    required this.wonContracts,
    required this.winRatePercent,
  });

  final int totalBidsPlaced;
  final int activeJobs;
  final int wonContracts;
  final double winRatePercent;
}

class LeadOpportunity {
  const LeadOpportunity({
    required this.id,
    required this.title,
    required this.tradeCategory,
    required this.customerName,
    required this.customerAvatarUrl,
    required this.coverImageUrl,
    required this.attachmentUrls,
    required this.locality,
    required this.city,
    required this.distanceKm,
    required this.minBudget,
    required this.maxBudget,
    required this.postedAt,
    required this.bidsCount,
    required this.requirementNote,
    required this.scopeItems,
    this.isUrgent = false,
    this.myBidAmount,
    this.myBidPitch,
  });

  final String id;
  final String title;
  final String tradeCategory;
  final String customerName;
  final String customerAvatarUrl;
  final String coverImageUrl;
  final List<String> attachmentUrls;
  final String locality;
  final String city;
  final double distanceKm;
  final int minBudget;
  final int maxBudget;
  final DateTime postedAt;
  final int bidsCount;
  final String requirementNote;
  final List<String> scopeItems;
  final bool isUrgent;
  final int? myBidAmount;
  final String? myBidPitch;

  bool get hasPlacedBid => myBidAmount != null;

  LeadOpportunity copyWith({
    int? bidsCount,
    int? myBidAmount,
    String? myBidPitch,
  }) =>
      LeadOpportunity(
        id: id,
        title: title,
        tradeCategory: tradeCategory,
        customerName: customerName,
        customerAvatarUrl: customerAvatarUrl,
        coverImageUrl: coverImageUrl,
        attachmentUrls: attachmentUrls,
        locality: locality,
        city: city,
        distanceKm: distanceKm,
        minBudget: minBudget,
        maxBudget: maxBudget,
        postedAt: postedAt,
        bidsCount: bidsCount ?? this.bidsCount,
        requirementNote: requirementNote,
        scopeItems: scopeItems,
        isUrgent: isUrgent,
        myBidAmount: myBidAmount ?? this.myBidAmount,
        myBidPitch: myBidPitch ?? this.myBidPitch,
      );
}

enum DeliveryMode {
  homeVisit('Home Visit'),
  studio('Studio / Parlour'),
  both('Home & Studio');

  const DeliveryMode(this.label);
  final String label;
}

class ServicePackageTier {
  const ServicePackageTier({
    required this.name,
    required this.price,
    required this.durationMinutes,
    required this.description,
  });

  final String name;
  final int price;
  final int durationMinutes;
  final String description;
}

class QuickServiceItem {
  const QuickServiceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.coverImageUrl,
    required this.basePrice,
    required this.durationMinutes,
    required this.deliveryMode,
    required this.isMonoPackSealed,
    required this.locality,
    required this.radiusKm,
    required this.packages,
    required this.inclusions,
    required this.exclusions,
    this.platformFeePercent = 12,
    this.isActive = true,
    this.bookingsCount = 0,
    this.rating = 4.8,
    this.description,
    this.brandName,
    this.categoryId,
    this.subcategoryId,
    this.subcategory,
    this.duration,
    this.tags,
    this.images = const [],
    this.vendorPayoutAmount,
  });

  final String id;
  final String title;
  final String category;
  final String coverImageUrl;
  final int basePrice;
  final int durationMinutes;
  final DeliveryMode deliveryMode;
  final bool isMonoPackSealed;
  final String locality;
  final int radiusKm;
  final List<ServicePackageTier> packages;
  final List<String> inclusions;
  final List<String> exclusions;
  final int platformFeePercent;
  final bool isActive;
  final int bookingsCount;
  final double rating;
  final String? description;
  final String? brandName;
  final int? categoryId;
  final int? subcategoryId;
  final String? subcategory;
  final String? duration;
  final String? tags;
  final List<String> images;
  final double? vendorPayoutAmount;

  int get vendorPayout =>
      vendorPayoutAmount?.round() ??
      (basePrice * (100 - platformFeePercent) / 100).round();

  factory QuickServiceItem.fromVendorJson(Map<String, dynamic> json) {
    final double parsedPrice = double.tryParse(json['base_price']?.toString() ?? '0') ?? 0.0;
    final double? parsedPayout = double.tryParse(json['vendor_payout']?.toString() ?? '');
    final List<dynamic> rawImages = json['images'] as List<dynamic>? ?? [];
    final List<String> imageList = rawImages.map((e) => e.toString()).toList();
    final String mainImg = (json['image_url'] as String?) ??
        (imageList.isNotEmpty ? imageList.first : '');

    final List<dynamic> rawInc = json['inclusions'] as List<dynamic>? ?? [];
    final List<String> incList = rawInc.map((e) => e.toString()).toList();

    final List<dynamic> rawExc = json['exclusions'] as List<dynamic>? ?? [];
    final List<String> excList = rawExc.map((e) => e.toString()).toList();

    final List<dynamic> rawPkgs = json['service_packages'] as List<dynamic>? ?? [];
    final List<ServicePackageTier> pkgList = rawPkgs
        .map((p) => ServicePackageTier(
              name: p['name']?.toString() ?? 'Standard Package',
              price: (double.tryParse(p['price']?.toString() ?? '0') ?? 0).toInt(),
              durationMinutes: int.tryParse(p['duration_minutes']?.toString() ?? '45') ?? 45,
              description: p['description']?.toString() ?? '',
            ))
        .toList();

    final durationStr = json['duration']?.toString() ?? '45 mins';
    final parsedMinutes = int.tryParse(durationStr.replaceAll(RegExp(r'[^0-9]'), '')) ?? 45;

    return QuickServiceItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: json['category']?.toString() ?? json['category_id']?.toString() ?? 'General',
      coverImageUrl: mainImg,
      images: imageList,
      basePrice: parsedPrice.toInt(),
      vendorPayoutAmount: parsedPayout,
      durationMinutes: parsedMinutes,
      deliveryMode: DeliveryMode.homeVisit,
      isMonoPackSealed: true,
      locality: json['locality']?.toString() ?? 'Indiranagar',
      radiusKm: (double.tryParse(json['service_radius_km']?.toString() ?? '10') ?? 10).round(),
      packages: pkgList,
      inclusions: incList,
      exclusions: excList,
      isActive: json['status'] == 'active',
      description: json['description']?.toString(),
      brandName: json['brand_name']?.toString(),
      categoryId: json['category_id'] as int?,
      subcategoryId: json['subcategory_id'] as int?,
      subcategory: json['subcategory']?.toString(),
      duration: durationStr,
      tags: json['tags']?.toString(),
    );
  }

  QuickServiceItem copyWith({
    bool? isActive,
    String? title,
    String? category,
    int? basePrice,
    String? description,
    List<String>? images,
    String? coverImageUrl,
  }) =>
      QuickServiceItem(
        id: id,
        title: title ?? this.title,
        category: category ?? this.category,
        coverImageUrl: coverImageUrl ?? this.coverImageUrl,
        basePrice: basePrice ?? this.basePrice,
        durationMinutes: durationMinutes,
        deliveryMode: deliveryMode,
        isMonoPackSealed: isMonoPackSealed,
        locality: locality,
        radiusKm: radiusKm,
        packages: packages,
        inclusions: inclusions,
        exclusions: exclusions,
        platformFeePercent: platformFeePercent,
        isActive: isActive ?? this.isActive,
        bookingsCount: bookingsCount,
        rating: rating,
        description: description ?? this.description,
        brandName: brandName,
        categoryId: categoryId,
        subcategoryId: subcategoryId,
        subcategory: subcategory,
        duration: duration,
        tags: tags,
        images: images ?? this.images,
        vendorPayoutAmount: vendorPayoutAmount,
      );
}

enum JobLifecycleStatus {
  scheduled('Scheduled'),
  heading('On The Way'),
  inProgress('In Progress'),
  completed('Completed');

  const JobLifecycleStatus(this.label);
  final String label;

  static JobLifecycleStatus fromJson(String? v) => switch (v) {
        'heading' => heading,
        'in_progress' => inProgress,
        'completed' => completed,
        _ => scheduled,
      };
}

class ServiceJob {
  const ServiceJob({
    required this.id,
    required this.bookingCode,
    required this.customerName,
    required this.customerPhone,
    required this.customerAvatarUrl,
    required this.serviceTitle,
    required this.packageName,
    required this.serviceImageUrl,
    required this.address,
    required this.distanceKm,
    required this.lat,
    required this.lng,
    required this.scheduledAt,
    required this.amount,
    required this.status,
    required this.startOtp,
    required this.completionOtp,
    this.beforePhotoUrl,
    this.afterPhotoUrl,
    this.customerNotes,
    this.paymentMode = 'COD',
    this.paymentStatus = 'pending',
  });

  final String id;
  final String bookingCode;
  final String customerName;
  final String customerPhone;
  final String customerAvatarUrl;
  final String serviceTitle;
  final String packageName;
  final String serviceImageUrl;
  final String address;
  final double distanceKm;
  final double lat;
  final double lng;
  final DateTime scheduledAt;
  final int amount;
  final JobLifecycleStatus status;
  final String startOtp;
  final String completionOtp;
  final String? beforePhotoUrl;
  final String? afterPhotoUrl;
  final String? customerNotes;
  final String paymentMode;
  final String paymentStatus;

  int get gstAmount => (amount * 0.05).round();
  int get platformFee => (amount * 0.10).round();
  int get netPartnerEarnings => amount - platformFee;

  factory ServiceJob.fromBookingJson(Map<String, dynamic> json) {
    final b = (json['booking'] as Map<String, dynamic>?) ?? json;
    return ServiceJob(
      id: b['booking_id']?.toString() ?? '1',
      bookingCode: 'BOOK-00${b['booking_id'] ?? 1}',
      customerName: b['customer_name'] as String? ?? 'Amit Kumar',
      customerPhone: (b['customer_phone'] as String?)?.isNotEmpty == true
          ? b['customer_phone'] as String
          : '9876543210',
      customerAvatarUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
      serviceTitle: b['service_name'] as String? ?? 'Home Service',
      packageName: b['status_display'] as String? ?? 'Provider Assigned / Awaiting Acceptance',
      serviceImageUrl: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=500',
      address: b['service_location'] as String? ?? 'Flat 304, 5th Main, Bengaluru 560034',
      distanceKm: 2.5,
      lat: 12.9716,
      lng: 77.5946,
      scheduledAt: DateTime.tryParse(b['booking_date'] as String? ?? '') ?? DateTime.now(),
      amount: (b['total_amount'] as num?)?.toInt() ?? 300,
      status: JobLifecycleStatus.fromJson(b['status'] as String? ?? b['booking_status'] as String?),
      startOtp: '1234',
      completionOtp: '654321',
      customerNotes: b['customer_notes'] as String? ?? 'Ring doorbell twice',
      paymentMode: b['payment_mode'] as String? ?? 'COD',
      paymentStatus: b['payment_status'] as String? ?? 'pending',
    );
  }

  ServiceJob copyWith({
    JobLifecycleStatus? status,
    String? beforePhotoUrl,
    String? afterPhotoUrl,
  }) =>
      ServiceJob(
        id: id,
        bookingCode: bookingCode,
        customerName: customerName,
        customerPhone: customerPhone,
        customerAvatarUrl: customerAvatarUrl,
        serviceTitle: serviceTitle,
        packageName: packageName,
        serviceImageUrl: serviceImageUrl,
        address: address,
        distanceKm: distanceKm,
        lat: lat,
        lng: lng,
        scheduledAt: scheduledAt,
        amount: amount,
        status: status ?? this.status,
        startOtp: startOtp,
        completionOtp: completionOtp,
        beforePhotoUrl: beforePhotoUrl ?? this.beforePhotoUrl,
        afterPhotoUrl: afterPhotoUrl ?? this.afterPhotoUrl,
      );
}

enum LedgerType { credit, debit }

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.referenceNo,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.amount,
    required this.type,
    required this.statusLabel,
    this.bookingId,
  });

  final String id;
  final String referenceNo;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final int amount;
  final LedgerType type;
  final String statusLabel;
  final String? bookingId;
}

class BankAccountDetails {
  const BankAccountDetails({
    required this.bankName,
    required this.accountHolder,
    required this.accountNumber,
    required this.ifscCode,
    required this.upiId,
    this.isVerified = true,
  });

  final String bankName;
  final String accountHolder;
  final String accountNumber;
  final String ifscCode;
  final String upiId;
  final bool isVerified;
}

class KycDocumentItem {
  const KycDocumentItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.docNumber,
    required this.previewImageUrl,
    required this.status,
  });

  final String id;
  final String title;
  final String subtitle;
  final String docNumber;
  final String previewImageUrl;
  final String status; // 'Verified' | 'Pending' | 'Rejected'

  KycDocumentItem copyWith({String? previewImageUrl, String? status}) => KycDocumentItem(
        id: id,
        title: title,
        subtitle: subtitle,
        docNumber: docNumber,
        previewImageUrl: previewImageUrl ?? this.previewImageUrl,
        status: status ?? this.status,
      );
}
