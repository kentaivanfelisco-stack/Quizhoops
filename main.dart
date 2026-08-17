import 'package:flutter/material.dart';
import 'login.dart';

void main() {
  runApp(const QUIZHOOPS());
}

class QUIZHOOPS extends StatelessWidget {
  const QUIZHOOPS({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QUIZHOOPS',
      home: const Login(),
    );
  }
}