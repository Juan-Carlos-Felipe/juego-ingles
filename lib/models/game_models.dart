import 'package:flutter/material.dart';

class GameCharacter {
  final String name;
  final String icon;
  final Color color;

  GameCharacter({
    required this.name,
    required this.icon,
    required this.color,
  });
}

class GameCategory {
  final String name;
  final String icon;
  final List<String> words;
  final Color color;

  GameCategory({
    required this.name,
    required this.icon,
    required this.words,
    required this.color,
  });
}

final List<GameCharacter> availableCharacters = [
  GameCharacter(name: 'Astronaut', icon: '👨‍🚀', color: Colors.blue),
  GameCharacter(name: 'Dinosaur', icon: '🦖', color: Colors.green),
  GameCharacter(name: 'Robot', icon: '🤖', color: Colors.grey),
  GameCharacter(name: 'Magic Cat', icon: '🐱‍👤', color: Colors.purple),
  GameCharacter(name: 'Alien', icon: '👽', color: Colors.lime),
  GameCharacter(name: 'Monster', icon: '👾', color: Colors.orange),
];

final List<GameCategory> availableCategories = [
  GameCategory(
    name: 'Fruits',
    icon: '🍎',
    color: Colors.redAccent,
    words: ['APPLE', 'BANANA', 'CHERRY', 'ORANGE', 'GRAPE'],
  ),
  GameCategory(
    name: 'Animals',
    icon: '🐶',
    color: Colors.brown,
    words: ['DOG', 'CAT', 'ELEPHANT', 'LION', 'TIGER'],
  ),
  GameCategory(
    name: 'Colors',
    icon: '🎨',
    color: Colors.blueAccent,
    words: ['RED', 'BLUE', 'GREEN', 'YELLOW', 'PINK'],
  ),
  GameCategory(
    name: 'School',
    icon: '🎒',
    color: Colors.teal,
    words: ['PENCIL', 'BOOK', 'ERASER', 'RULER', 'DESK'],
  ),
];
