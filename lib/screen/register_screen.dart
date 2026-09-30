import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_event.dart';
import 'package:grey_food_app/blocs/auth/auth_service.dart';
import 'package:grey_food_app/screen/login_screen.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/app_error_dialog.dart';
import 'package:grey_food_app/widget/app_logo.dart';
import 'package:grey_food_app/widget/custom_text_field.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();
  String _fullPhoneNumber = '';
  bool _isLoading = false;
  String? _confirmPasswordError;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_validatePasswordMatch);
    _confirmPasswordController.addListener(_validatePasswordMatch);
  }

  void _validatePasswordMatch() {
    if (_confirmPasswordController.text.isEmpty) {
      setState(() => _confirmPasswordError = null);
      return;
    }
    setState(() {
      _confirmPasswordError = _passwordController.text == _confirmPasswordController.text
          ? null
          : 'Passwords do not match';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _fullPhoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    if (_confirmPasswordError != null || _passwordController.text != _confirmPasswordController.text) {
      return;
    }

    if (_passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phoneNumber: _fullPhoneNumber,
      );

      if (!mounted) return;

      context.read<AuthBloc>().add(SignedUp(_emailController.text.trim()));
    } on Exception catch (e) {
      if (!mounted) return;
      showAppErrorDialog(
        context,
        title: 'Registration Error',
        message: _getErrorMessage(e),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getErrorMessage(Exception e) {
    final message = e.toString();
    if (message.contains('email-already-in-use')) {
      return 'That email is already registered';
    }
    if (message.contains('invalid-email')) {
      return 'That email address looks invalid';
    }
    if (message.contains('weak-password')) {
      return 'Password is too weak';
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                AppLogo(
                  foodsBorderColor: AppColors.authDarkText,
                  foodsTextStyle: AppTextStyles.authFoodsTag,
                ),

                const SizedBox(height: 24),

                Center(child: Text('REGISTER', style: AppTextStyles.authHeading)),

                const SizedBox(height: 28),

                CustomTextField(hint: 'Full Name', controller: _nameController),
                const SizedBox(height: 16),

                CustomTextField(hint: 'Email', controller: _emailController),
                const SizedBox(height: 16),

                IntlPhoneField(
                  initialCountryCode: 'NG',
                  decoration: InputDecoration(
                    hintText: 'Phone number',
                    hintStyle: AppTextStyles.inputLabel.copyWith(
                      color: AppColors.white.withValues(alpha: 0.52),
                      fontSize: 16,
                    ),
                    filled: true,
                    fillColor: AppColors.inputBorder.withValues(alpha: 0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: AppColors.inputBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide(color: AppColors.inputBorder),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onChanged: (phone) {
                    _fullPhoneNumber = phone.completeNumber;
                  },
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  hint: 'Password',
                  isPassword: true,
                  controller: _passwordController,
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  hint: 'Confirm Password',
                  isPassword: true,
                  controller: _confirmPasswordController,
                  errorText: _confirmPasswordError,
                ),
                const SizedBox(height: 12),

                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                      );
                    },
                    child: RichText(
                      text: TextSpan(
                        style: AppTextStyles.authLinkText,
                        children: const [
                          TextSpan(text: 'Already have an account?  '),
                          TextSpan(
                            text: 'Login here!',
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
                    onPressed: _isLoading ? null : _handleSignUp,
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
                        : Text('SIGN UP', style: AppTextStyles.authButton),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}