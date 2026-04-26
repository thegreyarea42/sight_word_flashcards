import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'providers/sight_word_provider.dart';
import 'screens/flashcard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const SightWordApp(),
    ),
  );
}

class SightWordApp extends StatelessWidget {
  const SightWordApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sight Word Flashcards',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Century Gothic',
        primarySwatch: Colors.blueGrey,
        scaffoldBackgroundColor: Colors.blueGrey[50],
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      home: const FlashcardScreen(),
    );
  }
}
