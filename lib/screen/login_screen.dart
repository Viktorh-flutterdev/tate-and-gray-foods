import 'package:flutter/material.dart';
import 'package:grey_food_app/utilities/theme.dart';
import 'package:grey_food_app/widget/auth_logo.dart';
import 'package:grey_food_app/widget/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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

                // Logo row (reused from splash, minus animation)
               const AuthLogo(),

                const Spacer(),

                // "LOGIN" heading, centered
                Center(child: Text('LOGIN', style: AppTextStyles.authHeading)),

                const SizedBox(height: 32),

                // Email/phone field
                CustomTextField(
                  hint: 'Email',
                  controller: _emailController,
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  hint: 'Password',
                  isPassword: true,
                  controller: _passwordController,
                ),
                const SizedBox(height: 12),

                // Sign up link
                              Center(
                child: TextButton(
                  onPressed: () {
                    // later: Navigator.push to SignupScreen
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

                const SizedBox(height: 20),

                // Login button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.inputBorder,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: Text('Login', style: AppTextStyles.authButton),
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

//   Widget _buildInputField({required String hint, bool isPassword = false}) {
//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.inputBorder.withValues(alpha: 0.15),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: AppColors.inputBorder),
//       ),
//       child: TextField(
//         obscureText: isPassword,
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle: AppTextStyles.inputLabel.copyWith(
//             color: AppColors.white.withValues(alpha: 0.52),
//           ),
//           border: InputBorder.none,
//           contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//         ),
//       ),
//     );
//   }
// }