import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pronunciation_game/providers/game_provider.dart';
import 'package:pronunciation_game/models/game_models.dart';

void main() {
  group('GameProvider Tests', () {
    test('Initial state should be empty', () {
      final provider = GameProvider();
      expect(provider.selectedCharacter, isNull);
      expect(provider.selectedCategory, isNull);
      expect(provider.score, 0);
      expect(provider.isLevelCompleted, isFalse);
    });

    test('Selecting character and category', () {
      final provider = GameProvider();
      final char = availableCharacters[0];
      final cat = availableCategories[0];

      provider.selectCharacter(char);
      provider.selectCategory(cat);

      expect(provider.selectedCharacter, char);
      expect(provider.selectedCategory, cat);
      expect(provider.currentWord, cat.words[0]);
    });

    test('Next word increases score and progresses', () {
      final provider = GameProvider();
      final cat = availableCategories[0];
      provider.selectCategory(cat);

      provider.nextWord();

      expect(provider.score, 10);
      expect(provider.currentWordIndex, 1);
      expect(provider.currentWord, cat.words[1]);
    });

    test('Level completion', () {
      final provider = GameProvider();
      final cat = GameCategory(
        name: 'Test',
        icon: 'T',
        mainColor: Colors.blue,
        gradient: [Colors.blue, Colors.blueAccent],
        words: ['ONE'],
      );
      provider.selectCategory(cat);

      provider.nextWord();

      expect(provider.score, 10);
      expect(provider.isLevelCompleted, isTrue);
    });
  });
}
