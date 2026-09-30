import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_event.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/app_logo.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:grey_food_app/blocs/auth/auth_service.dart';

class VerificationScreen extends StatefulWidget {
  final String email;

  const VerificationScreen({super.key, required this.email});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  final _authService = AuthService();
  int _secondsRemaining = 60;
  Timer? _resendTimer;
  Timer? _pollTimer;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    _startPollingForLinkVerification();
  }

  void _startResendTimer() {
    _secondsRemaining = 60;
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  void _startPollingForLinkVerification() {
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (timer) async {
      final isVerified = await _authService.checkEmailVerified();
      if (isVerified && mounted) {
        timer.cancel();
        _completeVerification();
      }
    });
  }

  void _completeVerification() {
  _resendTimer?.cancel();
  _pollTimer?.cancel();
  context.read<AuthBloc>().add(Verified());
}

  @override
  void dispose() {
    _otpController.dispose();
    _resendTimer?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    if (_otpController.text.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the full 6-digit code')),
      );
      return;
    }

    setState(() => _isVerifying = true);

    final success = await _authService.verifyOtp(_otpController.text);

    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (success) {
      _completeVerification();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid or expired code')),
      );
    }
  }

  Future<void> _handleResend() async {
    await _authService.resendVerification();
    _startResendTimer();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A new code has been sent')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryPurple, AppColors.white],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerLeft,
                  child: AppLogo(
                    foodsBorderColor: AppColors.authDarkText,
                    foodsTextStyle: AppTextStyles.authFoodsTag,
                  ),
                ),

                const SizedBox(height: 40),

                Text('VERIFY EMAIL', style: AppTextStyles.authHeading, textAlign: TextAlign.center),

                const SizedBox(height: 16),

                Text(
                  'Enter the code sent to\n${widget.email}',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.authLinkText,
                ),

                const SizedBox(height: 32),

                PinCodeTextField(
                  appContext: context,
                  length: 6,
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  animationType: AnimationType.fade,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(10),
                    fieldHeight: 48,
                    fieldWidth: 42,
                    activeColor: AppColors.inputBorder,
                    inactiveColor: AppColors.inputBorder.withValues(alpha: 0.4),
                    selectedColor: AppColors.primaryPurple,
                  ),
                  onChanged: (value) {},
                  onCompleted: (value) {
                    _handleVerify();
                  },
                ),

                const SizedBox(height: 16),

                Text(
                  'or click the verification link we sent to your email',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.promoBody,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isVerifying ? null : _handleVerify,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.inputBorder,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: _isVerifying
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                          )
                        : Text('VERIFY', style: AppTextStyles.authButton),
                  ),
                ),

                const SizedBox(height: 16),

                TextButton(
                  onPressed: _secondsRemaining == 0 ? _handleResend : null,
                  child: Text(
                    _secondsRemaining == 0
                        ? 'Resend code'
                        : 'Resend code in ${_secondsRemaining}s',
                    style: AppTextStyles.authLinkText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}