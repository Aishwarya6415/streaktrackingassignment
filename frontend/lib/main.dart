import 'package:flutter/material.dart';
import 'screens/streak_home.dart';
void main() => runApp(const StreakApp());

class StreakApp extends StatelessWidget {
  const StreakApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Streak',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const StreakHome(),
    );
  }
}
