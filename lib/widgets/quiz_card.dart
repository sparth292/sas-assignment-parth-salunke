import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';

class QuizCard extends StatefulWidget {
  const QuizCard({super.key});

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_shakeController);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoryProvider>(
      builder: (context, provider, _) {
        if (provider.quizState == QuizState.answeredWrong &&
            !_shakeController.isAnimating) {
          HapticFeedback.mediumImpact();
          _shakeController.forward(from: 0).then((_) {
            if (mounted) provider.resetWrongAnswer();
          });
        }

        return AnimatedOpacity(
          duration: const Duration(milliseconds: 500),
          opacity: provider.quizState != QuizState.hidden ? 1.0 : 0.0,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 500),
            offset: provider.quizState != QuizState.hidden
                ? Offset.zero
                : const Offset(0, 0.3),
            curve: Curves.easeOutBack,
            child: AnimatedBuilder(
              animation: _shakeAnimation,
              builder: (context, child) {
                final shakeX = math.sin(_shakeAnimation.value * 4 * math.pi) * 10;
                return Transform.translate(
                  offset: Offset(shakeX, 0),
                  child: child,
                );
              },
              child: _buildQuizContent(provider),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuizContent(StoryProvider provider) {
    final quiz = provider.quiz;
    final isAnimatingWrong = provider.quizState == QuizState.answeredWrong;
    final isCorrect = provider.quizState == QuizState.answeredCorrect;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCorrect
              ? const Color(0xFF4CAF50)
              : isAnimatingWrong
                  ? const Color(0xFFE57373)
                  : const Color(0xFFE0E0E0),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.quiz, color: Color(0xFFFF8C42), size: 22),
              const SizedBox(width: 8),
              Text(
                'Quick Quiz!',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFFF8C42),
                ),
              ),
              if (isCorrect) ...[
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4CAF50),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.white, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Correct!',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Text(
            quiz.question,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          ..._buildOptions(provider, quiz),
        ],
      ),
    );
  }

  List<Widget> _buildOptions(StoryProvider provider, dynamic quiz) {
    final options = quiz.options as List<String>;
    final isCorrect = provider.quizState == QuizState.answeredCorrect;
    final isAnimatingWrong = provider.quizState == QuizState.answeredWrong;

    final widgets = <Widget>[];
    for (int i = 0; i < options.length; i++) {
      final option = options[i];
      final isSelected = provider.selectedAnswer == option;
      final isRightAnswer = option == quiz.answer;

      Color bgColor = Colors.white;
      Color borderColor = const Color(0xFFE0E0E0);
      Color textColor = const Color(0xFF444444);
      IconData? icon;
      Color iconColor = const Color(0xFFCCCCCC);

      if (isCorrect && isRightAnswer) {
        bgColor = const Color(0xFFE8F5E9);
        borderColor = const Color(0xFF4CAF50);
        textColor = const Color(0xFF2E7D32);
        icon = Icons.check_circle;
        iconColor = const Color(0xFF4CAF50);
      } else if (isAnimatingWrong && isSelected) {
        bgColor = const Color(0xFFFFEBEE);
        borderColor = const Color(0xFFE57373);
        textColor = const Color(0xFFC62828);
        icon = Icons.cancel;
        iconColor = const Color(0xFFE57373);
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: isCorrect || isAnimatingWrong
                ? null
                : () => provider.selectAnswer(option),
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor, width: 2),
                boxShadow: isCorrect && isRightAnswer
                    ? [
                        BoxShadow(
                          color: const Color(0xFF4CAF50).withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isCorrect && isRightAnswer
                          ? const Color(0xFF4CAF50)
                          : isAnimatingWrong && isSelected
                              ? const Color(0xFFE57373)
                              : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: icon != null
                          ? Icon(icon, size: 16, color: iconColor)
                          : Text(
                              String.fromCharCode(65 + i),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: isCorrect && isRightAnswer
                                    ? Colors.white
                                    : isAnimatingWrong && isSelected
                                        ? Colors.white
                                        : const Color(0xFF888888),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      option,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return widgets;
  }
}
