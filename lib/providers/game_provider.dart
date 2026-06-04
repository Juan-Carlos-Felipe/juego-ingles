import 'package:flutter/material.dart';
import '../models/game_models.dart';

class GameProvider with ChangeNotifier {
  GameCharacter? _selectedCharacter;
  GameCategory? _selectedCategory;
  int _currentWordIndex = 0;
  int _score = 0;
  int _streak = 0;
  int _xp = 0;
  int _level = 1;
  bool _isLevelCompleted = false;
  bool _justLeveledUp = false;

  GameCharacter? get selectedCharacter => _selectedCharacter;
  GameCategory? get selectedCategory => _selectedCategory;
  int get currentWordIndex => _currentWordIndex;
  int get score => _score;
  int get streak => _streak;
  int get xp => _xp;
  int get level => _level;
  bool get isLevelCompleted => _isLevelCompleted;
  bool get justLeveledUp => _justLeveledUp;

  int get xpForNextLevel => _level * 100;
  double get xpProgress => _xp / xpForNextLevel;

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
    _isLevelCompleted = false;
    notifyListeners();
  }

  void nextWord() {
    if (_selectedCategory != null) {
      int baseXP = 20;
      int bonusXP = (_streak ~/ 3) * 5; // Bonus every 3 streak
      addXP(baseXP + bonusXP);

      _score += (10 + (_streak * 2)); // Higher score for higher streak
      _streak++;

      if (_currentWordIndex < _selectedCategory!.words.length - 1) {
        _currentWordIndex++;
      } else {
        _isLevelCompleted = true;
      }
      notifyListeners();
    }
  }

  void addXP(int amount) {
    _xp += amount;
    if (_xp >= xpForNextLevel) {
      _xp -= xpForNextLevel;
      _level++;
      _justLeveledUp = true;
    }
    notifyListeners();
  }

  void dismissLevelUp() {
    _justLeveledUp = false;
    notifyListeners();
  }

  void resetStreak() {
    _streak = 0;
    notifyListeners();
  }

  void resetGame() {
    _currentWordIndex = 0;
    _isLevelCompleted = false;
    notifyListeners();
  }
}
