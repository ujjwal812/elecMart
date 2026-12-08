enum KycStatus {
  notSubmitted,
  pending,
  verified,
  rejected;

  static KycStatus fromJson(String? v) => switch (v) {
        'pending' => pending,
        'verified' => verified,
        'rejected' => rejected,
        _ => notSubmitted,
      };

  String toJson() => switch (this) {
        notSubmitted => 'not_submitted',
        _ => name,
      };
}

/// Service partner profile.
class Partner {
  const Partner({
    required this.id,
    required this.name,
    required this.phone,
    required this.trade,
    required this.locality,
    required this.city,
    this.email,
    this.bio,
    this.businessName,
    this.avatarUrl,
    this.isOnline = false,
    this.kycStatus = KycStatus.notSubmitted,
    this.serviceRadiusKm = 10,
    this.rating = 0,
  });

  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? bio;
  final String trade;
  final String locality;
  final String city;
  final String? businessName;
  final String? avatarUrl;
  final bool isOnline;
  final KycStatus kycStatus;
  final int serviceRadiusKm;
  final double rating;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : '')).toUpperCase();
  }

  String get locationLabel => '$locality, $city';

  factory Partner.fromJson(Map<String, dynamic> json) => Partner(
        id: json['id'].toString(),
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        trade: json['trade'] as String? ?? '',
        locality: json['locality'] as String? ?? '',
        city: json['city'] as String? ?? '',
        businessName: json['business_name'] as String?,
        avatarUrl: json['avatar_url'] as String?,
        isOnline: json['is_online'] as bool? ?? false,
        kycStatus: KycStatus.fromJson(json['kyc_status'] as String?),
        serviceRadiusKm: (json['service_radius_km'] as num?)?.toInt() ?? 10,
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
      );

  factory Partner.fromVendorJson(Map<String, dynamic> json) => Partner(
        id: json['id']?.toString() ?? json['vendor_code']?.toString() ?? 'VEN004',
        name: json['name'] as String? ?? '',
        phone: json['mobile'] as String? ?? json['contact'] as String? ?? '',
        trade: json['trade'] as String? ?? 'AC, Electrical & Home Care',
        locality: json['address'] as String? ?? json['location'] as String? ?? '',
        city: json['location'] as String? ?? '',
        businessName: json['company_name'] as String? ?? json['business_name'] as String?,
        avatarUrl: (json['profile_image'] as String?)?.isNotEmpty == true
            ? json['profile_image'] as String
            : ((json['image'] as String?)?.isNotEmpty == true ? json['image'] as String : null),
        isOnline: json['is_online'] as bool? ?? false,
        kycStatus: KycStatus.pending,
        serviceRadiusKm: (json['experience'] as num?)?.toInt() ?? 10,
        rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      );

  factory Partner.fromUserJson(Map<String, dynamic> json) => Partner(
        id: json['id']?.toString() ?? 'VEN004',
        name: json['name'] as String? ?? 'Rajesh Sharma',
        phone: json['mobile'] as String? ?? '9876501234',
        trade: json['trade'] as String? ?? 'AC, Electrical & Home Care',
        locality: 'MG Road',
        city: 'Bengaluru',
        businessName: json['company_name'] as String? ?? json['name'] as String?,
        isOnline: true,
        kycStatus: KycStatus.verified,
        serviceRadiusKm: 12,
        rating: 4.9,
      );

  factory Partner.fromProviderProfileJson(Map<String, dynamic> json) {
    final p = (json['provider'] as Map<String, dynamic>?) ?? json;
    return Partner(
      id: p['id']?.toString() ?? '4',
      name: p['name'] as String? ?? 'Rajesh Sharma',
      phone: p['phone'] as String? ?? p['mobile'] as String? ?? '9876501234',
      email: p['email'] as String? ?? 'test.vendor.api@elecmart.test',
      bio: p['bio'] as String? ?? 'Licensed residential electrician',
      trade: p['trade'] as String? ?? 'AC, Electrical & Home Care',
      locality: p['city'] as String? ?? 'Bengaluru',
      city: p['city'] as String? ?? 'Bengaluru',
      businessName: p['business_name'] as String? ?? 'Reliable Electricals',
      avatarUrl: (p['profile_image'] as String?)?.isNotEmpty == true
          ? p['profile_image'] as String
          : ((p['image'] as String?)?.isNotEmpty == true ? p['image'] as String : null),
      isOnline: p['is_available'] as bool? ?? p['is_online'] as bool? ?? true,
      kycStatus: (p['kyc_status'] == 'approved' || p['is_verified'] == true)
          ? KycStatus.verified
          : KycStatus.fromJson(p['kyc_status'] as String?),
      serviceRadiusKm: (p['experience_years'] as num?)?.toInt() ?? 10,
      rating: (p['rating'] as num?)?.toDouble() ?? 4.8,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'trade': trade,
        'locality': locality,
        'city': city,
        'business_name': businessName,
        'avatar_url': avatarUrl,
        'is_online': isOnline,
        'kyc_status': kycStatus.toJson(),
        'service_radius_km': serviceRadiusKm,
        'rating': rating,
      };

  Partner copyWith({bool? isOnline, KycStatus? kycStatus, String? avatarUrl}) => Partner(
        id: id,
        name: name,
        phone: phone,
        trade: trade,
        locality: locality,
        city: city,
        businessName: businessName,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        isOnline: isOnline ?? this.isOnline,
        kycStatus: kycStatus ?? this.kycStatus,
        serviceRadiusKm: serviceRadiusKm,
        rating: rating,
      );
}
