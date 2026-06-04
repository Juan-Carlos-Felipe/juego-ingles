import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import '../providers/game_provider.dart';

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

  late AnimationController _bgController;
  late Animation<double> _bgAnimation;

  late AnimationController _micPulseController;
  late Animation<double> _micPulseAnimation;

  bool _isShake = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));

    // Jump Animation (Parabolic)
    _jumpController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _jumpAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -150.0).chain(CurveTween(curve: Curves.easeOut)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: -150.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)), weight: 50),
    ]).animate(_jumpController);

    // Background Scroll Animation
    _bgController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _bgAnimation = Tween<double>(begin: 0, end: -200).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.easeInOut),
    );

    // Mic Pulse
    _micPulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _micPulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _micPulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    _jumpController.dispose();
    _bgController.dispose();
    _micPulseController.dispose();
    super.dispose();
  }

  void _initSpeech() async {
    await _speechToText.initialize();
    if (mounted) setState(() {});
  }

  void _startListening() async {
    _micPulseController.repeat(reverse: true);
    await _speechToText.listen(
      onResult: _onSpeechResult,
      localeId: 'en_US',
    );
    if (mounted) setState(() {});
  }

  void _stopListening() async {
    _micPulseController.stop();
    _micPulseController.reset();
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
    _bgController.forward(from: 0);

    try {
      await _audioPlayer.play(AssetSource('success.mp3'));
    } catch (_) {}

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        final provider = context.read<GameProvider>();
        provider.nextWord();
        if (provider.isLevelCompleted) {
          _confettiController.play();
        }
        setState(() {
          _lastWords = '';
        });
      }
    });
  }

  void _onFailure() {
    setState(() {
      _isShake = true;
    });
    context.read<GameProvider>().resetStreak();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _isShake = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    if (provider.isLevelCompleted) return _buildLevelCompletedScreen();

    return Scaffold(
      body: Stack(
        children: [
          // Scrolling Background
          AnimatedBuilder(
            animation: _bgAnimation,
            builder: (context, child) {
              return Positioned(
                left: _bgAnimation.value,
                right: -400,
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: provider.selectedCategory?.gradient ?? [Colors.blue, Colors.green],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Opacity(
                    opacity: 0.1,
                    child: Center(
                      child: Text(
                        (provider.selectedCategory?.icon ?? '') * 50,
                        style: const TextStyle(fontSize: 100),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Game Layer
          SafeArea(
            child: Column(
              children: [
                _buildTopHUD(provider),
                const Spacer(),
                _buildWordCard(provider),
                const Spacer(),
                _buildCharacterArea(provider),
                _buildMicButton(),
                const SizedBox(height: 40),
              ],
            ),
          ),

          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHUD(GameProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 20)),
                    const SizedBox(width: 5),
                    Text(
                      'STREAK: ${provider.streak}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.black),
                    ),
                  ],
                ),
              ),
              Text(
                'SCORE: ${provider.score}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.black, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: provider.progress,
              minHeight: 12,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWordCard(GameProvider provider) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      child: Container(
        key: ValueKey(provider.currentWord),
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              provider.currentWord,
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.black, letterSpacing: 2),
            ),
            if (_lastWords.isNotEmpty)
              Padding(
                padding: const EdgeInsets.top(10),
                child: Text(
                  '"$_lastWords"',
                  style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic, fontSize: 20),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacterArea(GameProvider provider) {
    return Container(
      height: 200,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _jumpAnimation,
            builder: (context, child) {
              return Positioned(
                bottom: 20,
                left: 0,
                child: Transform.translate(
                  offset: Offset(0, _jumpAnimation.value),
                  child: _isShake
                      ? TweenAnimationBuilder(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 300),
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(value < 0.5 ? -5 : 5, 0),
                              child: child,
                            );
                          },
                          child: _buildCharacterIcon(provider),
                        )
                      : _buildCharacterIcon(provider),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterIcon(GameProvider provider) {
    return Column(
      children: [
        Text(
          provider.selectedCharacter?.icon ?? '👤',
          style: const TextStyle(fontSize: 100),
        ),
        Text(
          provider.selectedCharacter?.name ?? '',
          style: const TextStyle(fontWeight: FontWeight.black, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildMicButton() {
    return ScaleTransition(
      scale: _micPulseAnimation,
      child: GestureDetector(
        onLongPressStart: (_) => _startListening(),
        onLongPressEnd: (_) => _stopListening(),
        onTapDown: (_) => _startListening(),
        onTapUp: (_) => _stopListening(),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _speechToText.isListening ? Colors.redAccent : Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: (_speechToText.isListening ? Colors.redAccent : Colors.deepPurple).withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Icon(
            _speechToText.isListening ? Icons.mic : Icons.mic_none,
            size: 48,
            color: _speechToText.isListening ? Colors.white : Colors.deepPurple,
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCompletedScreen() {
    return Scaffold(
      backgroundColor: Colors.deepPurple,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 100)),
            const SizedBox(height: 20),
            const Text(
              'VICTORY!',
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.black, color: Colors.white),
            ),
            const SizedBox(height: 40),
            _buildNeoButton('CONTINUE', () {
              context.read<GameProvider>().resetGame();
              Navigator.popUntil(context, ModalRoute.withName('/theme-selection'));
            }),
            TextButton(
              onPressed: () {
                context.read<GameProvider>().resetGame();
                Navigator.popUntil(context, ModalRoute.withName('/'));
              },
              child: const Text('GO HOME', style: TextStyle(color: Colors.white70)),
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
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        decoration: BoxDecoration(
          color: Colors.greenAccent,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0xFF00A86B), offset: Offset(0, 6))],
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.black, color: Colors.white),
        ),
      ),
    );
  }
}
