import 'package:flutter/material.dart';
import 'package:frontend/spalshScreen.dart';
import 'package:frontend/login.dart';

void main() {
  runApp(const BotaniqueApp());
}

class BotaniqueApp extends StatelessWidget {
  const BotaniqueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BOTANIQUÉ',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const SplashScreen(),
      routes: {'/login': (_) => const LoginPage()},
    );
  }
}
