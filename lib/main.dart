import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:grey_food_app/firebase_options.dart';
// import 'package:grey_food_app/screen/home_screen.dart';
// import 'package:grey_food_app/screen/location_screen.dart';
// import 'package:grey_food_app/screen/order_screen.dart';
//  import 'package:grey_food_app/screen/login_screen.dart';
import 'package:grey_food_app/screen/register_screen.dart';
// import 'package:grey_food_app/screen/register_screen.dart';
// import 'package:grey_food_app/screen/user_profile_screen.dart';
// import 'package:grey_food_app/screen/splash_screens.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Grey Food App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const RegisterScreen(),
    );
  }
}