import 'package:flutter/material.dart';
import '../features/home/presentation/home_page.dart';

class AuroraApp extends StatelessWidget {
  const AuroraApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AURORA',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B6CFF)),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF7F8FC),
    ),
    home: const HomePage(),
  );
}
