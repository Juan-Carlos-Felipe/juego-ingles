import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import '../providers/game_provider.dart';
import '../widgets/parallax_background.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  final SpeechToText _speechToText = SpeechToText();
  String _lastWords = '';
  late ConfettiController _confettiController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Animations
  late AnimationController _jumpController;
  late Animation<double> _jumpAnimation;

  late AnimationController _worldController; // Continuous world movement

  late AnimationController _objectController; // Floating object
  late Animation<double> _objectSlideAnimation;

  bool _isShake = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));

    // Jump
    _jumpController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _jumpAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -180.0).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: -180.0, end: 0.0).chain(CurveTween(curve: Curves.easeInCubic)), weight: 50),
    ]).animate(_jumpController);

    // Continuous World Movement
    _worldController = AnimationController(
      duration: const Duration(seconds: 60),
      vsync: this,
    )..repeat();

    // Floating Object Entry
    _objectController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _objectSlideAnimation = Tween<double>(begin: 400, end: 0).animate(
      CurvedAnimation(parent: _objectController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    _jumpController.dispose();
    _worldController.dispose();
    _objectController.dispose();
    super.dispose();
  }

  void _initSpeech() async {
    await _speechToText.initialize();
    if (mounted) setState(() {});
  }

  void _startListening() async {
    await _speechToText.listen(
      onResult: _onSpeechResult,
      localeId: 'en_US',
    );
    if (mounted) setState(() {});
  }

  void _stopListening() async {
    await _speechToText.stop();
    if (mounted) setState(() {});
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (mounted) {
      setState(() {
        _lastWords = result.recognizedWords;
      });
    }
    if (result.finalResult) {
      _checkMatch(_lastWords);
    }
  }

  void _checkMatch(String recognized) {
    final provider = context.read<GameProvider>();
    final target = provider.currentWord.replaceAll(' ', '').toLowerCase();
    final heard = recognized.replaceAll(' ', '').toLowerCase();

    if (heard.contains(target)) {
      _onSuccess();
    } else {
      _onFailure();
    }
  }

  void _onSuccess() async {
    _jumpController.forward(from: 0);

    try {
      await _audioPlayer.play(AssetSource('success.mp3'));
    } catch (_) {}

    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _objectController.reverse().then((_) {
          final provider = context.read<GameProvider>();
          provider.nextWord();
          if (provider.isLevelCompleted) {
            _confettiController.play();
          } else {
            _objectController.forward();
          }
          setState(() => _lastWords = '');
        });
      }
    });
  }

  void _onFailure() {
    setState(() => _isShake = true);
    context.read<GameProvider>().resetStreak();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _isShake = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();

    return Scaffold(
      body: Stack(
        children: [
          // Dynamic Parallax
          AnimatedBuilder(
            animation: _worldController,
            builder: (context, _) {
              return ParallaxBackground(
                scrollOffset: _worldController.value * -10000,
                gradient: provider.selectedCategory?.gradient ?? [Colors.blue, Colors.purple],
                icon: provider.selectedCategory?.icon ?? '⭐',
              );
            },
          ),

          // Main Game Layer
          SafeArea(
            child: Column(
              children: [
                _buildGlassHUD(provider),
                const Spacer(),
                _buildGameplayArea(provider),
                const Spacer(),
                _buildMicControl(),
                const SizedBox(height: 30),
              ],
            ),
          ),

          // Level Up Overlay
          if (provider.justLeveledUp) _buildLevelUpOverlay(provider),

          // Victory Overlay
          if (provider.isLevelCompleted) _buildVictoryOverlay(provider),

          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassHUD(GameProvider provider) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            children: [
              Row(
                children: [
                  _buildStatItem('🌟 LVL', provider.level.toString()),
                  const Spacer(),
                  _buildStatItem('🔥', provider.streak.toString()),
                  const Spacer(),
                  _buildStatItem('🏆', provider.score.toString()),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('XP', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: provider.xpProgress,
                        minHeight: 8,
                        backgroundColor: Colors.white10,
                        valueColor: const AlwaysStoppedAnimation(Colors.amberAccent),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.black)),
      ],
    );
  }

  Widget _buildGameplayArea(GameProvider provider) {
    return Container(
      height: 400,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Target Object
          AnimatedBuilder(
            animation: _objectSlideAnimation,
            builder: (context, _) {
              return Positioned(
                right: 60 + _objectSlideAnimation.value,
                top: 100,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
                      ),
                      child: Text(provider.selectedCategory?.icon ?? '⭐', style: const TextStyle(fontSize: 60)),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
                      ),
                      child: Text(
                        provider.currentWord,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.black, letterSpacing: 1),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Player
          Positioned(
            left: 60,
            bottom: 50,
            child: AnimatedBuilder(
              animation: _jumpAnimation,
              builder: (context, _) {
                return Transform.translate(
                  offset: Offset(_isShake ? 5 : 0, _jumpAnimation.value),
                  child: Column(
                    children: [
                      Text(
                        provider.selectedCharacter?.icon ?? '👤',
                        style: const TextStyle(fontSize: 100),
                      ),
                      Text(
                        provider.selectedCharacter?.name ?? '',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMicControl() {
    bool isListening = _speechToText.isListening;
    return GestureDetector(
      onTapDown: (_) => _startListening(),
      onTapUp: (_) => _stopListening(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isListening ? Colors.redAccent : Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isListening ? Colors.redAccent : Colors.white).withOpacity(0.4),
              blurRadius: isListening ? 40 : 20,
              spreadRadius: isListening ? 10 : 0,
            )
          ],
        ),
        child: Icon(
          isListening ? Icons.mic : Icons.mic_none,
          size: 48,
          color: isListening ? Colors.white : Colors.deepPurple,
        ),
      ),
    );
  }

  Widget _buildLevelUpOverlay(GameProvider provider) {
    return Container(
      color: Colors.black54,
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('✨', style: TextStyle(fontSize: 80)),
            const Text(
              'LEVEL UP!',
              style: TextStyle(color: Colors.amber, fontSize: 50, fontWeight: FontWeight.black),
            ),
            Text(
              'Now Level ${provider.level}',
              style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => provider.dismissLevelUp(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('AWESOME!', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVictoryOverlay(GameProvider provider) {
    return Container(
      color: Colors.deepPurple.withOpacity(0.9),
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🏆', style: TextStyle(fontSize: 100)),
            const Text(
              'WORLD COMPLETE!',
              style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.black),
            ),
            const SizedBox(height: 20),
            Text(
              'Final Score: ${provider.score}',
              style: const TextStyle(color: Colors.white70, fontSize: 24),
            ),
            const SizedBox(height: 50),
            _buildNeoButton('PLAY AGAIN', () {
              provider.resetGame();
              Navigator.popUntil(context, ModalRoute.withName('/theme-selection'));
            }),
            TextButton(
              onPressed: () {
                provider.resetGame();
                Navigator.popUntil(context, ModalRoute.withName('/'));
              },
              child: const Text('EXIT TO HOME', style: TextStyle(color: Colors.white54)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNeoButton(String label, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.greenAccent,
          borderRadius: BorderRadius.circular(30),
          boxShadow: const [BoxShadow(color: Color(0xFF00A86B), offset: Offset(0, 8))],
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.black, color: Colors.white),
        ),
      ),
    );
  }
}
