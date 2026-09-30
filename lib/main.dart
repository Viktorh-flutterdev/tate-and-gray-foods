import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_bloc.dart';
import 'package:grey_food_app/blocs/auth/auth_event.dart';
import 'package:grey_food_app/blocs/auth/auth_service.dart';
import 'package:grey_food_app/blocs/auth/auth_state.dart';
import 'package:grey_food_app/blocs/auth/biometric_service.dart';
import 'package:grey_food_app/firebase_options.dart';
import 'package:grey_food_app/widget/app_loading_overlay.dart';
import 'package:grey_food_app/widget/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(AuthService(), BiometricService())..add(AppStarted()),
      child: MaterialApp(
        title: 'Grey Food App',
        theme: ThemeData(primarySwatch: Colors.blue),
        debugShowCheckedModeBanner: false,
        builder: (context, child) {
          return Stack(
            children: [
              child!,
              BlocBuilder<AuthBloc, AuthState>(
                buildWhen: (previous, current) =>
                    (previous is AuthLoading) != (current is AuthLoading),
                builder: (context, state) => state is AuthLoading
                    ? const AppLoadingOverlay()
                    : const SizedBox.shrink(),
              ),
            ],
          );
        },
        home: const AuthWrapper(),
      ),
    );
  }
}
