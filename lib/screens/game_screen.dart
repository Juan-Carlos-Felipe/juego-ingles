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

class _GameScreenState extends State<GameScreen> {
  final SpeechToText _speechToText = SpeechToText();
  String _lastWords = '';
  late ConfettiController _confettiController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isJumping = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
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
    setState(() {});
  }

  void _stopListening() async {
    await _speechToText.stop();
    setState(() {});
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    setState(() {
      _lastWords = result.recognizedWords;
    });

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
    }
  }

  void _onSuccess() async {
    setState(() {
      _isJumping = true;
    });

    // Play success sound
    // Using a system sound or short beep if no asset is provided
    try {
      await _audioPlayer.play(AssetSource('success.mp3'));
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isJumping = false;
        });

        final provider = context.read<GameProvider>();
        provider.nextWord();

        if (provider.isLevelCompleted) {
          _confettiController.play();
        }

        _lastWords = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final character = provider.selectedCharacter;

    if (provider.isLevelCompleted) {
      return _buildLevelCompletedScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${provider.selectedCategory?.name} Practice'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(10),
          child: LinearProgressIndicator(
            value: provider.progress,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Background UI
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Score: ${provider.score}',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              Center(
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.deepPurple, width: 4),
                    ),
                    child: Text(
                      provider.currentWord,
                      style: const TextStyle(
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _lastWords.isEmpty ? 'Press the mic and speak' : '"$_lastWords"',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 100), // Space for character
            ],
          ),

          // Character
          Positioned(
            bottom: 40,
            left: 40,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(0, _isJumping ? -100 : 0, 0),
              child: Column(
                children: [
                  Text(
                    character?.icon ?? '👤',
                    style: const TextStyle(fontSize: 100),
                  ),
                  Text(
                    character?.name ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          // Confetti (just in case)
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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.large(
        onPressed: _speechToText.isNotListening ? _startListening : _stopListening,
        backgroundColor: _speechToText.isListening ? Colors.red : Colors.deepPurple,
        child: Icon(
          _speechToText.isNotListening ? Icons.mic : Icons.mic_off,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildLevelCompletedScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: true,
            ),
            const Text(
              '🎉',
              style: TextStyle(fontSize: 100),
            ),
            const SizedBox(height: 20),
            const Text(
              'LEVEL COMPLETED!',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Final Score: ${context.read<GameProvider>().score}',
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                context.read<GameProvider>().resetGame();
                Navigator.popUntil(context, ModalRoute.withName('/theme-selection'));
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
              ),
              child: const Text('Play Another Category'),
            ),
            TextButton(
              onPressed: () {
                context.read<GameProvider>().resetGame();
                Navigator.popUntil(context, ModalRoute.withName('/'));
              },
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}
