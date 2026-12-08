import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../app.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/partner_provider.dart';
import '../../services/mock_data.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_network_image.dart';

/// Section 3A: Mobile OTP Login (manual OTP entry — Play Store SMS-policy compliant).
class OtpLoginScreen extends StatefulWidget {
  const OtpLoginScreen({super.key});

  @override
  State<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends State<OtpLoginScreen> {
  final _phoneCtrl = TextEditingController(text: '9876501234');
  final _otpCtrl = TextEditingController(text: '662371');
  bool _otpSent = false;
  bool _sendingOtp = false;
  int _secondsLeft = AppConstants.otpResendSeconds;
  Timer? _timer;

  Future<void> _sendOtp() async {
    final mobile = _phoneCtrl.text.trim();
    if (mobile.length != AppConstants.mobileLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 10-digit mobile number.')),
      );
      return;
    }

    setState(() => _sendingOtp = true);

    try {
      final res = await context.read<PartnerProvider>().sendOtp(mobile);
      if (!mounted) return;

      final serverOtp = res?['otp']?.toString();
      if (serverOtp != null && serverOtp.isNotEmpty) {
        _otpCtrl.text = serverOtp;
      }

      final message = res?['message']?.toString() ?? 'OTP sent successfully.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$message${serverOtp != null ? " (Code: $serverOtp)" : ""}',
          ),
        ),
      );

      setState(() {
        _otpSent = true;
        _secondsLeft = AppConstants.otpResendSeconds;
      });

      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        if (_secondsLeft <= 1) {
          t.cancel();
          setState(() => _secondsLeft = 0);
        } else {
          setState(() => _secondsLeft -= 1);
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text('Failed to send OTP: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _sendingOtp = false);
      }
    }
  }

  bool _loggingIn = false;

  Future<void> _login() async {
    final mobile = _phoneCtrl.text.trim();
    final otp = _otpCtrl.text.trim();

    if (otp.length != AppConstants.otpLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter all 6 digits of the OTP.')),
      );
      return;
    }

    setState(() => _loggingIn = true);

    String? error;
    try {
      error = await context.read<PartnerProvider>().verifyOtpLogin(
            mobile: mobile,
            otp: otp,
          );
    } catch (e) {
      error = e.toString();
    } finally {
      if (mounted) {
        setState(() => _loggingIn = false);
      }
    }

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Text('Login failed: $error'),
        ),
      );
    } else {
      final name = context.read<PartnerProvider>().partner?.name ?? 'Partner';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Welcome back, $name! Logged in successfully.')),
      );
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
    }
  }

  void _navigateToRegister() {
    Navigator.of(context).pushNamed(AppRoutes.register);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Partner OTP Sign-In')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                const AppNetworkImage(
                  url: MockData.imgAcService,
                  width: double.infinity,
                  height: 170,
                ),
                Container(
                  height: 170,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppColors.navy.withValues(alpha: 0.88),
                        AppColors.primary.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                  alignment: Alignment.bottomLeft,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grow Your Service Business',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Zero-commission direct leads • Instant bank payouts',
                        style: TextStyle(color: Color(0xFFDBEAFE), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('Mobile Number', style: t.labelLarge),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneCtrl,
            maxLength: 10,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              prefixText: '${AppConstants.countryCode}  ',
              counterText: '',
              hintText: '10-digit mobile number',
            ),
          ),
          const SizedBox(height: 16),
          if (!_otpSent) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _sendingOtp ? null : _sendOtp,
                icon: _sendingOtp
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(_sendingOtp ? 'Sending OTP...' : 'Send 6-Digit OTP / Login'),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('OR', style: t.bodySmall?.copyWith(color: AppColors.textMuted)),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _navigateToRegister,
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Register as New Partner'),
              ),
            ),
          ] else ...[
            Text('Enter 6-Digit Verification OTP', style: t.labelLarge),
            const SizedBox(height: 4),
            Text(
              'Enter the code manually (Play Store privacy compliant — no SMS read access). Demo OTP: 123456',
              style: t.bodySmall,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _otpCtrl,
              maxLength: 6,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(
                letterSpacing: 10,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
              decoration: const InputDecoration(counterText: ''),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _secondsLeft > 0
                      ? 'Resend OTP in ${_secondsLeft}s'
                      : "Didn't receive the code?",
                  style: t.bodySmall,
                ),
                TextButton(
                  onPressed: _secondsLeft == 0 ? _sendOtp : null,
                  child: const Text('Resend OTP'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _loggingIn ? null : _login,
                icon: _loggingIn
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.verified_rounded, size: 18),
                label: Text(_loggingIn ? 'Logging in...' : 'Verify & Login'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _navigateToRegister,
                icon: const Icon(Icons.person_add_rounded, size: 18),
                label: const Text('Register as New Partner'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Partner Registration / Edit Trade Profile screen.
class PartnerRegistrationScreen extends StatefulWidget {
  const PartnerRegistrationScreen({super.key});

  @override
  State<PartnerRegistrationScreen> createState() => _PartnerRegistrationScreenState();
}

class _PartnerRegistrationScreenState extends State<PartnerRegistrationScreen> {
  static const _trades = [
    'AC, Electrical & Home Care',
    'Salon & Beauty',
    'Electrician',
    'Plumber',
    'Deep Cleaning',
    'Carpentry',
  ];

  static const _subcategories = [
    'Split AC Jet Service',
    'Gas Charging',
    'MCB & Wiring',
    'Inverter Setup',
    'Bridal Makeup',
    'Hydra Facial',
    'Kitchen Deep Clean',
  ];

  late TextEditingController _nameCtrl;
  late TextEditingController _bizCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _mobileCtrl;
  late TextEditingController _passwordCtrl;
  late TextEditingController _locationCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _dobCtrl;
  late TextEditingController _idProofCtrl;
  late TextEditingController _experienceCtrl;

  String _gender = 'male';
  late String _selectedTrade;
  final Set<String> _selectedSubs = {'Split AC Jet Service', 'Gas Charging', 'MCB & Wiring'};
  double _radiusKm = 12;
  bool _submitting = false;
  bool _obscurePassword = true;
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    final p = context.read<PartnerProvider>().partner ?? MockData.demoPartner;
    _nameCtrl = TextEditingController(text: p.name.isNotEmpty ? p.name : 'Rajesh Sharma');
    _bizCtrl = TextEditingController(text: p.businessName ?? 'Reliable Electricals');
    _emailCtrl = TextEditingController(text: 'test.vendor.api@elecmart.test');
    _mobileCtrl = TextEditingController(text: p.phone.isNotEmpty ? p.phone : '9876501234');
    _passwordCtrl = TextEditingController(text: 'Password123');
    _locationCtrl = TextEditingController(text: p.city.isNotEmpty ? p.city : 'Bengaluru');
    _addressCtrl = TextEditingController(
      text: p.locality.isNotEmpty ? p.locality : '12 MG Road, Bengaluru',
    );
    _dobCtrl = TextEditingController(text: '1995-05-15');
    _idProofCtrl = TextEditingController(text: 'AADHAAR-123456');
    _experienceCtrl = TextEditingController(text: '5');
    _selectedTrade = _trades.contains(p.trade) ? p.trade : _trades.first;
    _radiusKm = p.serviceRadiusKm.toDouble();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _bizCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _passwordCtrl.dispose();
    _locationCtrl.dispose();
    _addressCtrl.dispose();
    _dobCtrl.dispose();
    _idProofCtrl.dispose();
    _experienceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (picked != null) {
        setState(() => _selectedImagePath = picked.path);
      }
    } catch (e) {
      debugPrint("Image picker error: $e");
    }
  }

  Future<void> _pickDob() async {
    final initial = DateTime.tryParse(_dobCtrl.text.trim()) ?? DateTime(1995, 5, 15);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobCtrl.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty || _mobileCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name and mobile number.')),
      );
      return;
    }

    debugPrint("========== VENDOR SIGNUP UI SUBMIT ==========");
    setState(() => _submitting = true);

    final signupPayload = <String, dynamic>{
      'name': _nameCtrl.text.trim(),
      'company_name': _bizCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'mobile': _mobileCtrl.text.trim(),
      'password': _passwordCtrl.text.trim(),
      'location': _locationCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'dob': _dobCtrl.text.trim(),
      'gender': _gender,
      'id_proof': _idProofCtrl.text.trim(),
      'experience': int.tryParse(_experienceCtrl.text.trim()) ?? 5,
    };

    final updatePayload = <String, dynamic>{
      'business_name': _bizCtrl.text.trim(),
      'contact_phone': _mobileCtrl.text.trim(),
      'city': _locationCtrl.text.trim(),
      'experience_years': int.tryParse(_experienceCtrl.text.trim()) ?? 5,
      'bio': 'Licensed residential electrician',
    };

    String? error;
    try {
      final provider = context.read<PartnerProvider>();
      if (provider.partner != null && ModalRoute.of(context)?.settings.name != AppRoutes.register) {
        error = await provider.updateProviderProfile(updatePayload, imagePath: _selectedImagePath);
      } else {
        error = await provider.signupVendor(signupPayload);
      }
    } catch (e) {
      error = e.toString();
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppColors.error, content: Text('Signup error: $error')),
      );
    } else {
      final biz = _bizCtrl.text.trim().isNotEmpty ? _bizCtrl.text.trim() : _nameCtrl.text.trim();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Service provider '$biz' registered successfully. Profile is under verification.",
          ),
        ),
      );
      if (Navigator.of(context).canPop() &&
          ModalRoute.of(context)?.settings.name != AppRoutes.register) {
        Navigator.of(context).pop();
      } else {
        Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Service Provider Signup')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Stack(
              children: [
                UserPhotoAvatar(
                  name: _nameCtrl.text,
                  imageUrl: _selectedImagePath ?? MockData.partnerAvatar,
                  radius: 42,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: InkWell(
                    onTap: _pickImage,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryAction,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Full Name', style: t.labelLarge),
          const SizedBox(height: 6),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline_rounded),
              hintText: 'e.g. Rajesh Sharma',
            ),
          ),
          const SizedBox(height: 14),
          Text('Company / Business Name', style: t.labelLarge),
          const SizedBox(height: 6),
          TextField(
            controller: _bizCtrl,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.business_rounded),
              hintText: 'e.g. Reliable Electricals',
            ),
          ),
          const SizedBox(height: 14),
          Text('Mobile Number', style: t.labelLarge),
          const SizedBox(height: 6),
          TextField(
            controller: _mobileCtrl,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.phone_android_rounded),
              prefixText: '${AppConstants.countryCode}  ',
              counterText: '',
              hintText: '9876501234',
            ),
          ),
          const SizedBox(height: 14),
          Text('Email Address', style: t.labelLarge),
          const SizedBox(height: 6),
          TextField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.email_outlined),
              hintText: 'vendor@example.com',
            ),
          ),
          const SizedBox(height: 14),
          Text('Password', style: t.labelLarge),
          const SizedBox(height: 6),
          TextField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Location / City', style: t.labelLarge),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _locationCtrl,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.location_city_rounded),
                        hintText: 'Bengaluru',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Experience (Years)', style: t.labelLarge),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _experienceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.work_outline_rounded),
                        suffixText: 'yrs',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Full Address', style: t.labelLarge),
          const SizedBox(height: 6),
          TextField(
            controller: _addressCtrl,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.home_outlined),
              hintText: 'Door No, Street, Locality',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Date of Birth (YYYY-MM-DD)', style: t.labelLarge),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _dobCtrl,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.calendar_month_rounded),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.event_rounded),
                          onPressed: _pickDob,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gender', style: t.labelLarge),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _gender,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.person_pin_rounded),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'male', child: Text('Male')),
                        DropdownMenuItem(value: 'female', child: Text('Female')),
                        DropdownMenuItem(value: 'other', child: Text('Other')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _gender = v);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text('ID Proof Number', style: t.labelLarge),
          const SizedBox(height: 6),
          TextField(
            controller: _idProofCtrl,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.badge_outlined),
              hintText: 'AADHAAR / PAN Number',
            ),
          ),
          const SizedBox(height: 14),
          Text('Primary Trade Category', style: t.labelLarge),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            initialValue: _selectedTrade,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.category_rounded),
            ),
            items: [
              for (final tr in _trades) DropdownMenuItem(value: tr, child: Text(tr)),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _selectedTrade = v);
            },
          ),
          const SizedBox(height: 14),
          Text('Subcategories Offered', style: t.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final sub in _subcategories)
                FilterChip(
                  label: Text(sub),
                  selected: _selectedSubs.contains(sub),
                  onSelected: (on) => setState(() {
                    if (on) {
                      _selectedSubs.add(sub);
                    } else {
                      _selectedSubs.remove(sub);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Service Coverage Radius', style: t.labelLarge),
              Text(
                '${_radiusKm.round()} km',
                style: const TextStyle(
                  color: AppColors.primaryAction,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          Slider(
            value: _radiusKm,
            min: 3,
            max: 30,
            divisions: 27,
            onChanged: (v) => setState(() => _radiusKm = v),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: _submitting ? null : _save,
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_circle_rounded, size: 18),
              label: Text(_submitting ? 'Registering Provider...' : 'Submit & Register Provider'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Multi-section Terms & Privacy viewer with live keyword search, TOC & checkbox.
class TermsPrivacyScreen extends StatefulWidget {
  const TermsPrivacyScreen({super.key});

  @override
  State<TermsPrivacyScreen> createState() => _TermsPrivacyScreenState();
}

class _TermsPrivacyScreenState extends State<TermsPrivacyScreen> {
  String _query = '';
  bool _accepted = true;
  int _selectedSection = 0;

  static const _sections = [
    (
      '1. Partner Code & Hygiene Standards',
      'Partners offering Salon, Facial, and Cleaning services must carry 100% sealed single-dose Mono-Packs and open them in front of the customer. Arrive within 15 minutes of the confirmed time slot.'
    ),
    (
      '2. Bidding Credits & Lead Fairness',
      'Each live lead quotation uses 1 Bid Credit. If a customer cancels an unviewed request within 2 hours, the Bid Credit is automatically refunded to your ProPartner Credits Wallet.'
    ),
    (
      '3. Secure OTP Job Lifecycle',
      'Always verify the 4-digit Start OTP before beginning work and the Completion OTP after uploading Before/After photos. Never ask customers for OTPs over phone prior to arrival.'
    ),
    (
      '4. Payouts, Taxes & Bank Settlements',
      'Net earnings are credited to your ProPartner Wallet immediately upon Completion OTP verification. Instant IMPS/UPI withdrawals to verified bank accounts carry zero transfer fees.'
    ),
    (
      '5. Privacy & Google Play Compliance',
      'ProPartner never reads your personal SMS messages, call logs, or private photo gallery. Calls open in your native phone dialer, and document uploads use the secure Android Photo Picker.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = [
      for (var i = 0; i < _sections.length; i++)
        if (q.isEmpty ||
            _sections[i].$1.toLowerCase().contains(q) ||
            _sections[i].$2.toLowerCase().contains(q))
          (i, _sections[i].$1, _sections[i].$2),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Terms & Privacy Policy')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search policy keywords (e.g. OTP, payout, mono-pack)...',
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _sections.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text('Section ${i + 1}'),
                selected: _selectedSection == i,
                onSelected: (_) => setState(() => _selectedSection = i),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, idx) {
                final (secIdx, title, body) = filtered[idx];
                final highlighted = secIdx == _selectedSection;
                return AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: highlighted ? AppColors.primaryAction : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(body, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Column(
              children: [
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _accepted,
                  onChanged: (v) => setState(() => _accepted = v ?? false),
                  title: const Text(
                    'I agree to the ProPartner Service Partner Terms & Privacy Policy.',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _accepted ? () => Navigator.of(context).pop() : null,
                    child: const Text('Accept & Continue'),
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
