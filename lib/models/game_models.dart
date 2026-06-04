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
  final List<Color> gradient;
  final Color mainColor;
  final int levelRequirement;

  GameCategory({
    required this.name,
    required this.icon,
    required this.words,
    required this.gradient,
    required this.mainColor,
    this.levelRequirement = 1,
  });
}

final List<GameCharacter> availableCharacters = [
  GameCharacter(name: 'Dinosaur', icon: '🦖', color: Colors.green),
  GameCharacter(name: 'Robot', icon: '🤖', color: Colors.grey),
  GameCharacter(name: 'Magic Cat', icon: '🐱‍👤', color: Colors.purple),
  GameCharacter(name: 'Astronaut', icon: '🚀', color: Colors.blue),
  GameCharacter(name: 'Unicorn', icon: '🦄', color: Colors.pink),
  GameCharacter(name: 'Fox', icon: '🦊', color: Colors.orange),
];

final List<GameCategory> availableCategories = [
  GameCategory(
    name: 'Fruits',
    icon: '🍓',
    mainColor: Colors.redAccent,
    gradient: [Color(0xFFFF5F6D), Color(0xFFFFC371)],
    words: ['STRAWBERRY', 'APPLE', 'BANANA', 'CHERRY', 'ORANGE', 'GRAPE'],
    levelRequirement: 1,
  ),
  GameCategory(
    name: 'Animals',
    icon: '🦁',
    mainColor: Colors.orange,
    gradient: [Color(0xFFF2994A), Color(0xFFF2C94C)],
    words: ['LION', 'TIGER', 'ELEPHANT', 'DOG', 'CAT', 'ZEBRA'],
    levelRequirement: 1,
  ),
  GameCategory(
    name: 'Colors',
    icon: '🎨',
    mainColor: Colors.blueAccent,
    gradient: [Color(0xFF2193b0), Color(0xFF6dd5ed)],
    words: ['BLUE', 'RED', 'GREEN', 'YELLOW', 'PINK', 'PURPLE'],
    levelRequirement: 2,
  ),
  GameCategory(
    name: 'School',
    icon: '🎒',
    mainColor: Colors.teal,
    gradient: [Color(0xFF11998e), Color(0xFF38ef7d)],
    words: ['PENCIL', 'BOOK', 'ERASER', 'RULER', 'DESK', 'CHAIR'],
    levelRequirement: 3,
  ),
];
