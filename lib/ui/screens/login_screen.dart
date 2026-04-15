import 'package:flutter/material.dart';

import '../../core/models/user_profile.dart';
import '../../data/local/database_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onLoginSuccess});

  final VoidCallback onLoginSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String _tempOtp = '123456';

  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _otpSent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _mobileController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Mobile Login',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _otpSent
                            ? 'Enter temporary OTP: 123456'
                            : 'Enter your mobile number',
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _mobileController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        enabled: !_otpSent && !_isLoading,
                        decoration: const InputDecoration(
                          labelText: 'Mobile Number',
                          border: OutlineInputBorder(),
                          counterText: '',
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_otpSent)
                        TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          enabled: !_isLoading,
                          decoration: const InputDecoration(
                            labelText: 'OTP',
                            border: OutlineInputBorder(),
                            counterText: '',
                          ),
                        ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _isLoading
                            ? null
                            : (_otpSent ? _verifyOtpAndLogin : _sendOtp),
                        child: Text(_otpSent ? 'Login' : 'Send OTP'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _sendOtp() {
    final mobile = _mobileController.text.trim();
    if (mobile.length != 10 || int.tryParse(mobile) == null) {
      _showSnack('Enter valid 10 digit mobile number');
      return;
    }

    setState(() => _otpSent = true);
    _showSnack('Temporary OTP sent: $_tempOtp');
  }

  Future<void> _verifyOtpAndLogin() async {
    final otp = _otpController.text.trim();
    final mobile = _mobileController.text.trim();
    if (otp != _tempOtp) {
      _showSnack('Invalid OTP');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await DatabaseService.instance.saveUser(
        UserProfile(
          name: 'GeoReminder User',
          mobile: mobile,
          year: DateTime.now().year,
        ),
      );
      if (!mounted) return;
      widget.onLoginSuccess();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
