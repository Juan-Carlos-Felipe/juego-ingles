import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/game_provider.dart';
import 'screens/home_screen.dart';
import 'screens/character_selection_screen.dart';
import 'screens/theme_selection_screen.dart';
import 'screens/game_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => GameProvider(),
      child: const PronunciationGameApp(),
    ),
  );
}

class PronunciationGameApp extends StatelessWidget {
  const PronunciationGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pronunciation Game',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/character-selection': (context) => const CharacterSelectionScreen(),
        '/theme-selection': (context) => const ThemeSelectionScreen(),
        '/game': (context) => const GameScreen(),
      },
    );
  }
}
