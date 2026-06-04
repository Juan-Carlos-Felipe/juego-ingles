import 'package:flutter/material.dart';
import '../models/game_models.dart';

class GameProvider with ChangeNotifier {
  GameCharacter? _selectedCharacter;
  GameCategory? _selectedCategory;
  int _currentWordIndex = 0;
  int _score = 0;
  int _streak = 0;
  bool _isLevelCompleted = false;

  GameCharacter? get selectedCharacter => _selectedCharacter;
  GameCategory? get selectedCategory => _selectedCategory;
  int get currentWordIndex => _currentWordIndex;
  int get score => _score;
  int get streak => _streak;
  bool get isLevelCompleted => _isLevelCompleted;

  String get currentWord => _selectedCategory?.words[_currentWordIndex] ?? '';
  double get progress => _selectedCategory == null
      ? 0
      : (_currentWordIndex / _selectedCategory!.words.length);

  void selectCharacter(GameCharacter character) {
    _selectedCharacter = character;
    notifyListeners();
  }

  void selectCategory(GameCategory category) {
    _selectedCategory = category;
    _currentWordIndex = 0;
    _score = 0;
    _streak = 0;
    _isLevelCompleted = false;
    notifyListeners();
  }

  void nextWord() {
    if (_selectedCategory != null) {
      _score += 10;
      _streak++;
      if (_currentWordIndex < _selectedCategory!.words.length - 1) {
        _currentWordIndex++;
      } else {
        _isLevelCompleted = true;
      }
      notifyListeners();
    }
  }

  void resetStreak() {
    _streak = 0;
    notifyListeners();
  }

  void resetGame() {
    _currentWordIndex = 0;
    _score = 0;
    _streak = 0;
    _isLevelCompleted = false;
    notifyListeners();
  }
}
