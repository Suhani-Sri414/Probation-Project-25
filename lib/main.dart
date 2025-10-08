import 'package:flutter/material.dart';
import 'package:quizee_app/login.dart';
import 'package:quizee_app/signup.dart';
import 'package:quizee_app/splash.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      routes: {
        'login': (context) => const MyLogin(),
        'signup': (context) => const MySignUp(),
      },
    );
  }
}

