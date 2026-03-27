import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_models.dart';
import '../../state/app_controller.dart';
import '../../widgets/shared_widgets.dart';

class PendingAuthData {
  const PendingAuthData({
    required this.name,
    this.phone = '',
  });

  final String name;
  final String phone;

  PendingAuthData copyWith({
    String? name,
    String? phone,
  }) {
    return PendingAuthData(
      name: name ?? this.name,
      phone: phone ?? this.phone,
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(AppRoutes.language);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 124,
              height: 124,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.gold.withOpacity(0.6)),
              ),
              child: Icon(
                Icons.star_rounded,
                size: 64,
                color: AppTheme.gold,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Sharia Decrees',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: AppTheme.gold,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'SHARIA DECREES',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.gold.withOpacity(0.8),
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 32),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.gold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String _selectedLanguage = 'pashto';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    return Scaffold(
      backgroundColor: AppTheme.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Text(
                'Select Your Language',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.gold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Choose your preferred language',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white70,
                    ),
              ),
              const SizedBox(height: 32),
              ...controller.languages.map((language) {
                final selected = _selectedLanguage == language.code;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => setState(() => _selectedLanguage = language.code),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.gold : Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppTheme.gold
                              : Colors.white.withOpacity(0.18),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(language.flag, style: const TextStyle(fontSize: 28)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  language.nativeName,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: selected ? AppTheme.primary : Colors.white,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  language.name,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: selected
                                            ? AppTheme.primary.withOpacity(0.7)
                                            : Colors.white70,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            selected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: selected ? AppTheme.primary : Colors.white54,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  controller.selectLanguage(_selectedLanguage);
                  Navigator.of(context).pushNamed(AppRoutes.register);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: AppTheme.primary,
                ),
                child: const Text('Continue'),
              ),
              const SizedBox(height: 12),
              Text(
                'You can change this later in settings',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white54,
                    ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  static const _provinces = <String, List<String>>{
    'Kabul': ['Kabul City', 'Paghman', 'Deh Sabz', 'Shakardara'],
    'Kandahar': ['Kandahar City', 'Arghandab', 'Daman', 'Panjwai'],
    'Herat': ['Herat City', 'Injil', 'Guzara', 'Karokh'],
    'Balkh': ['Mazar-i-Sharif', 'Dehdadi', 'Nahr-i-Shahi'],
  };

  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _province = 'Kabul';
  String _district = 'Kabul City';
  String _gender = 'male';
  bool _submitting = false;

  bool get _isValid {
    return _nameController.text.trim().length >= 2 &&
        _passwordController.text.length >= 6 &&
        _passwordController.text == _confirmPasswordController.text;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text('Create Account', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Set your profile and password to continue.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Full Name'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _province,
            decoration: const InputDecoration(labelText: 'Province'),
            items: _provinces.keys
                .map((province) => DropdownMenuItem(value: province, child: Text(province)))
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() {
                _province = value;
                _district = _provinces[value]!.first;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _district,
            decoration: const InputDecoration(labelText: 'District'),
            items: (_provinces[_province] ?? const <String>[])
                .map((district) => DropdownMenuItem(value: district, child: Text(district)))
                .toList(),
            onChanged: (value) => setState(() => _district = value ?? _district),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: ['male', 'female'].map((gender) {
              return ChoiceChip(
                label: Text(gender.toUpperCase()),
                selected: _gender == gender,
                onSelected: (_) => setState(() => _gender = gender),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _confirmPasswordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              helperText: _confirmPasswordController.text.isNotEmpty &&
                      _passwordController.text != _confirmPasswordController.text
                  ? 'Passwords do not match'
                  : 'Min. 6 characters',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: !_isValid || _submitting
                ? null
                : () async {
                    setState(() => _submitting = true);
                    await Future<void>.delayed(const Duration(milliseconds: 700));
                    if (!mounted) return;
                    Navigator.of(context).pushNamed(
                      AppRoutes.phone,
                      arguments: PendingAuthData(name: _nameController.text.trim()),
                    );
                  },
            child: Text(_submitting ? 'Creating Account...' : 'Continue'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.login),
            child: const Text('Already have an account? Log In'),
          ),
        ],
      ),
    );
  }
}

class PhoneEntryScreen extends StatefulWidget {
  const PhoneEntryScreen({
    super.key,
    this.seedData,
  });

  final PendingAuthData? seedData;

  @override
  State<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends State<PhoneEntryScreen> {
  final _phoneController = TextEditingController();

  bool get _isValid => _phoneController.text.replaceAll(RegExp(r'\D'), '').length >= 9;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seed = widget.seedData ?? const PendingAuthData(name: 'Ahmad');
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text('Enter Phone Number', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'We will send a verification code to this number.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '7XX XXX XXX',
              prefixText: '+93 ',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          const SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Example formats'),
                SizedBox(height: 8),
                Text('700 123 456'),
                Text('788 654 321'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: !_isValid
                ? null
                : () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.otp,
                      arguments: seed.copyWith(
                        phone: '+93 ${_phoneController.text.trim()}',
                      ),
                    );
                  },
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }
}

class OtpVerificationScreen extends StatefulWidget {
  const OtpVerificationScreen({
    super.key,
    this.seedData,
  });

  final PendingAuthData? seedData;

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _codeController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 120;
  bool _verifying = false;
  String? _error;

  bool get _canResend => _secondsLeft == 0;
  bool get _canVerify => _codeController.text.length == 6 && !_verifying;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = 120;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft == 0) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft -= 1);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seed = widget.seedData ?? const PendingAuthData(name: 'Ahmad', phone: '+93 700 123 456');
    final controller = context.read<AppController>();
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text('Verification Code', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Enter the code sent to ${seed.phone}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'OTP Code',
              hintText: '123456',
              counterText: '',
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 12),
          if (_error != null)
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.red),
            ),
          const SizedBox(height: 12),
          SectionCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _canResend ? 'You can resend now' : 'Resend in $minutes:$seconds',
                ),
                TextButton(
                  onPressed: !_canResend
                      ? null
                      : () {
                          _codeController.clear();
                          setState(() => _error = null);
                          _startTimer();
                        },
                  child: const Text('Resend'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: !_canVerify
                ? null
                : () async {
                    setState(() {
                      _verifying = true;
                      _error = null;
                    });
                    final result = await controller.verifyOtp(
                      phone: seed.phone,
                      code: _codeController.text.trim(),
                      name: seed.name,
                    );
                    if (!mounted) return;
                    if (!result.success) {
                      setState(() {
                        _verifying = false;
                        _error = result.message;
                      });
                      return;
                    }
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.home,
                      (route) => false,
                    );
                  },
            child: Text(_verifying ? 'Verifying...' : 'Verify'),
          ),
        ],
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  bool get _isValid =>
      _phoneController.text.replaceAll(RegExp(r'\D'), '').length >= 9 &&
      _passwordController.text.length >= 6;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppController controller) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await controller.login(
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!result.success || result.route == null) {
      setState(() => _error = result.error);
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      result.route!,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text('Welcome Back', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Sign in to continue to your dashboard.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              prefixText: '+93 ',
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          if (_error != null)
            Text(
              _error!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.red),
            ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: !_isValid || _loading ? null : () => _submit(controller),
            child: Text(_loading ? 'Signing In...' : 'Login'),
          ),
          const SizedBox(height: 24),
          SectionCard(
            title: 'Demo Login',
            subtitle: 'Quick access for the role-based admin flows from the React app.',
            child: Column(
              children: controller.demoCredentials.map((credential) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton(
                    onPressed: _loading
                        ? null
                        : () {
                            _phoneController.text = credential.phone;
                            _passwordController.text = credential.password;
                            _submit(controller);
                          },
                    child: Row(
                      children: [
                        const Icon(Icons.login_rounded),
                        const SizedBox(width: 12),
                        Expanded(child: Text(credential.label)),
                        Text(
                          '${credential.phone} / ${credential.password}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.register),
            child: const Text('Create Account'),
          ),
        ],
      ),
    );
  }
}
