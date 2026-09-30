import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_event.dart';
import 'package:grey_food_app/blocs/auth/auth_service.dart';
import 'package:grey_food_app/blocs/auth/biometric_service.dart';
import 'package:grey_food_app/screen/register_screen.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/app_error_dialog.dart';
import 'package:grey_food_app/widget/app_logo.dart';
import 'package:grey_food_app/widget/custom_text_field.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in both fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
  await _authService.signIn(
    email: _emailController.text.trim(),
    password: _passwordController.text,
  );

  if (!mounted) return;

  final biometricService = BiometricService();
  final alreadyEnabled = await biometricService.isEnabled();
  final alreadyAsked = await biometricService.hasAskedBefore();
  final supported = await biometricService.isDeviceSupported();

  if (!alreadyEnabled && !alreadyAsked && supported) {
    if (!mounted) return;
    final wantsToEnable = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Enable quick login?', style: AppTextStyles.authHeading.copyWith(fontSize: 20)),
        content: Text(
          'Use your fingerprint, Face ID, or device PIN to log in faster next time.',
          style: AppTextStyles.authLinkText,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('Not now', style: AppTextStyles.authLinkText),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('Enable', style: AppTextStyles.authLinkText.copyWith(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (wantsToEnable == true) {
      final success = await biometricService.authenticate();
      if (success) await biometricService.setEnabled(true);
    }
    await biometricService.markAsked();
  }

      if (!mounted) return;

      context.read<AuthBloc>().add(LoggedIn());
    } on Exception catch (e) {
      if (!mounted) return;
      showAppErrorDialog(
        context,
        title: 'Login failed',
        message: _getErrorMessage(e),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getErrorMessage(Exception e) {
    final message = e.toString();
    if (message.contains('user-not-found') ||
        message.contains('wrong-password') ||
        message.contains('invalid-credential')) {
      return 'Incorrect email or password';
    }
    if (message.contains('invalid-email')) {
      return 'That email address looks invalid';
    }
    if (message.contains('network-request-failed')) {
      return 'Check your internet connection';
    }
    return 'Something went wrong. Please try again';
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                AppLogo(
                  foodsBorderColor: AppColors.authDarkText,
                  foodsTextStyle: AppTextStyles.authFoodsTag,
                ),

                const Spacer(),

                Center(child: Text('LOGIN', style: AppTextStyles.authHeading)),

                const SizedBox(height: 32),

                CustomTextField(hint: 'Email', controller: _emailController),
                const SizedBox(height: 16),

                CustomTextField(
                  hint: 'Password',
                  isPassword: true,
                  controller: _passwordController,
                ),

                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
                      );
                    },
                    child: Text('Forgot password?', style: AppTextStyles.authLinkText),
                  ),
                ),

                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterScreen()),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        style: AppTextStyles.authLinkText,
                        children: const [
                          TextSpan(text: "Don't have an account? "),
                          TextSpan(
                            text: 'sign up here!',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.inputBorder,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
                          )
                        : Text('Login', style: AppTextStyles.authButton),
                  ),
                ),

                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}