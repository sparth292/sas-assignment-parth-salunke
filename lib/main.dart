import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/story_provider.dart';
import 'screens/story_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => StoryProvider(),
      child: const PebloApp(),
    ),
  );
}

class PebloApp extends StatelessWidget {
  const PebloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peblo Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C3FB6),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const StoryScreen(),
    );
  }
}
