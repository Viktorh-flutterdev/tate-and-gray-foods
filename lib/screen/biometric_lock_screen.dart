import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_event.dart';
import 'package:grey_food_app/blocs/auth/biometric_service.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/app_logo.dart';

class BiometricLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const BiometricLockScreen({super.key, required this.onUnlocked});

  @override
  State<BiometricLockScreen> createState() => _BiometricLockScreenState();
}

class _BiometricLockScreenState extends State<BiometricLockScreen> {
  final _biometricService = BiometricService();
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    // Prompt automatically the moment this screen appears
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryUnlock());
  }

  Future<void> _tryUnlock() async {
    setState(() => _isChecking = true);
    final success = await _biometricService.authenticate();
    if (!mounted) return;
    setState(() => _isChecking = false);
    if (success) widget.onUnlocked();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppLogo(
                fontSize: 32,
                foodsBorderColor: AppColors.primaryPurple,
                foodsTextStyle: AppTextStyles.foodsTag,
              ),
              const SizedBox(height: 32),
              Icon(Icons.fingerprint, size: 64, color: AppColors.primaryPurple),
              const SizedBox(height: 16),
              Text(
                'Unlock to continue',
                style: AppTextStyles.authHeading.copyWith(fontSize: 20),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isChecking ? null : _tryUnlock,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryPurple,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  child: _isChecking
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                        )
                      : Text('Try Again', style: AppTextStyles.authButton),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.read<AuthBloc>().add(LoggedOut()),
                child: Text('Use password instead', style: AppTextStyles.authLinkText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}