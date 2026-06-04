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

  GameCategory({
    required this.name,
    required this.icon,
    required this.words,
    required this.gradient,
    required this.mainColor,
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
    gradient: [Colors.orangeAccent, Colors.redAccent],
    words: ['STRAWBERRY', 'APPLE', 'BANANA', 'CHERRY', 'ORANGE', 'GRAPE'],
  ),
  GameCategory(
    name: 'Animals',
    icon: '🦁',
    mainColor: Colors.brown,
    gradient: [Colors.yellow.shade700, Colors.brown.shade400],
    words: ['LION', 'TIGER', 'ELEPHANT', 'DOG', 'CAT', 'ZEBRA'],
  ),
  GameCategory(
    name: 'Colors',
    icon: '🎨',
    mainColor: Colors.blueAccent,
    gradient: [Colors.cyanAccent, Colors.blueAccent],
    words: ['BLUE', 'RED', 'GREEN', 'YELLOW', 'PINK', 'PURPLE'],
  ),
  GameCategory(
    name: 'School',
    icon: '🎒',
    mainColor: Colors.teal,
    gradient: [Colors.greenAccent, Colors.teal],
    words: ['PENCIL', 'BOOK', 'ERASER', 'RULER', 'DESK', 'CHAIR'],
  ),
];
