import 'package:flutter/material.dart';
import 'widgets/micro_interactions_kit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Media Pembelajaran Kuis - UI Kit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Sans',
      ),
      home: const MicroInteractionsShowcasePage(),
    );
  }
}
