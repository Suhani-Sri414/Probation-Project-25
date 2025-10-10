import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:quizee_app/firebase_options.dart';
import 'package:quizee_app/splash.dart';
import 'package:quizee_app/login.dart';
import 'package:quizee_app/signup.dart';
import 'package:quizee_app/default_page.dart';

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
      title: 'Quizee App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          }
          if (snapshot.hasData) {
            return const DefaultPage();
          }
          return const MyLogin();
        },
      ),
      routes: {
        'login': (context) => const MyLogin(),
        'signup': (context) => const MySignUp(),
        'default_page': (context) => const DefaultPage(),
      },
    );
  }
}
