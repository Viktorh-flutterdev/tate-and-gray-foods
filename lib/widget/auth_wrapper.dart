import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_state.dart';
import 'package:grey_food_app/screen/splash_screens.dart';
import 'package:grey_food_app/screen/login_screen.dart';
import 'package:grey_food_app/screen/register_screen.dart';
import 'package:grey_food_app/screen/verification_screen.dart';
import 'package:grey_food_app/screen/biometric_lock_screen.dart';
import 'package:grey_food_app/screen/main_shell.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _biometricPassed = false;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) => current is! AuthLoading,
      buildWhen: (previous, current) => current is! AuthLoading,
      listener: (context, state) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      builder: (context, state) {
        if (state is Authenticated) {
          if (state.requiresUnlock && !_biometricPassed) {
            return BiometricLockScreen(
              onUnlocked: () => setState(() => _biometricPassed = true),
            );
          }
          return const MainShell();
        } else if (state is Unverified) {
          return VerificationScreen(email: state.email);
        } else if (state is Unauthenticated) {
          return const LoginScreen();
        } else if (state is NewDevice) {
          return const RegisterScreen();
        }
        return const SplashScreen();
      },
    );
  }
}