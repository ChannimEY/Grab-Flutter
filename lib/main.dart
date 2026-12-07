import 'package:flutter/material.dart';

import 'data/home_repository.dart';
import 'screens/home_page.dart';

void main() {
  runApp(const GrabDemoApp());
}

class GrabDemoApp extends StatelessWidget {
  const GrabDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    const grabGreen = Color(0xFF00A86B);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Grab Home',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: grabGreen),
      ),
      home: GrabHomePage(repository: DemoHomeRepository()),
    );
  }
}
