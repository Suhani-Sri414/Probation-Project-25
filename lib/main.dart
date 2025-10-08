import 'package:flutter/material.dart';
import 'package:quizee_app/login.dart';
import 'package:quizee_app/signup.dart';

void main() {
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    initialRoute: 'login',
    routes: {
      'login': (context) => MyLogin(),
      'signup': (context) => MySignUp(),
      },
  ));
}

