import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import '../providers/story_provider.dart';
import '../widgets/ai_buddy.dart';
import '../widgets/story_card.dart';
import '../widgets/quiz_card.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key});

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<StoryProvider>(
        builder: (context, provider, _) {
          if (provider.quizState == QuizState.answeredCorrect &&
              !_confettiController.state.toString().contains('playing')) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _confettiController.play();
            });
          }

          return Stack(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF6C3FB6),
                      Color(0xFF4A90D9),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.auto_awesome, color: Colors.yellow, size: 22),
                              const SizedBox(width: 8),
                              const Text(
                                'Peblo',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const Spacer(),
                              if (!provider.isIdle)
                                GestureDetector(
                                  onTap: () => provider.stopAndReset(),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.refresh, color: Colors.white, size: 16),
                                        SizedBox(width: 4),
                                        Text(
                                          'Reset',
                                          style: TextStyle(color: Colors.white, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        AiBuddy(
                          mood: provider.buddyMood,
                          size: 120,
                        ),
                        const SizedBox(height: 8),
                        _buildBuddyLabel(provider),
                        const SizedBox(height: 20),
                        const StoryCard(),
                        const SizedBox(height: 16),
                        if (provider.storyState == StoryState.completed ||
                            provider.quizState != QuizState.hidden)
                          const QuizCard(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality: BlastDirectionality.explosive,
                  numberOfParticles: 25,
                  colors: const [
                    Colors.yellow,
                    Color(0xFFFF6B9D),
                    Color(0xFF4FC3F7),
                    Color(0xFF81C784),
                    Color(0xFFFFB74D),
                  ],
                  maxBlastForce: 35,
                  minBlastForce: 10,
                  gravity: 0.06,
                  particleDrag: 0.02,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBuddyLabel(StoryProvider provider) {
    String label;
    switch (provider.buddyMood) {
      case BuddyMood.happy:
        label = 'Pip is ready to play!';
      case BuddyMood.listening:
        label = 'Pip is listening...';
      case BuddyMood.celebrating:
        label = 'Pip is cheering for you!';
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        label,
        key: ValueKey(provider.buddyMood),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
