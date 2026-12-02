
import 'package:flutter/material.dart';
import 'screens/login_page.dart';

void main() {
  runApp(const SesaranApp());
}

class SesaranApp extends StatelessWidget {
  const SesaranApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SESARANA Laundry',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const LoginPage(),
    );
  }
}
