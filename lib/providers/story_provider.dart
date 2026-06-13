import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/quiz_model.dart';

enum StoryState { idle, loading, playing, completed, error }
enum QuizState { hidden, showing, answeredCorrect, answeredWrong }
enum BuddyMood { happy, listening, celebrating }

class StoryProvider extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();

  StoryState _storyState = StoryState.idle;
  QuizState _quizState = QuizState.hidden;
  BuddyMood _buddyMood = BuddyMood.happy;
  String? _selectedAnswer;
  String? _errorMessage;

  final QuizModel _quiz = const QuizModel(
    question: 'What colour was Pip the Robot\'s lost gear?',
    options: ['Red', 'Green', 'Blue', 'Yellow'],
    answer: 'Blue',
  );

  StoryState get storyState => _storyState;
  QuizState get quizState => _quizState;
  BuddyMood get buddyMood => _buddyMood;
  QuizModel get quiz => _quiz;
  String? get selectedAnswer => _selectedAnswer;
  String? get errorMessage => _errorMessage;
  bool get isIdle => _storyState == StoryState.idle;
  bool get isLoading => _storyState == StoryState.loading;
  bool get isPlaying => _storyState == StoryState.playing;
  bool get isCompleted => _storyState == StoryState.completed;
  bool get hasError => _storyState == StoryState.error;

  StoryProvider() {
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.1);

    _tts.setCompletionHandler(() {
      _storyState = StoryState.completed;
      _buddyMood = BuddyMood.listening;
      _quizState = QuizState.showing;
      notifyListeners();
    });

    _tts.setErrorHandler((msg) {
      _storyState = StoryState.error;
      _errorMessage = 'Oops! Could not read the story right now.';
      _buddyMood = BuddyMood.happy;
      notifyListeners();
    });
  }

  Future<void> playStory() async {
    _storyState = StoryState.loading;
    _errorMessage = null;
    _buddyMood = BuddyMood.listening;
    notifyListeners();

    const storyText =
        'Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...';

    try {
      await _tts.speak(storyText);
      _storyState = StoryState.playing;
      notifyListeners();
    } catch (e) {
      _storyState = StoryState.error;
      _errorMessage = 'Oops! Could not read the story right now.';
      _buddyMood = BuddyMood.happy;
      notifyListeners();
    }
  }

  void selectAnswer(String answer) {
    _selectedAnswer = answer;
    if (answer == _quiz.answer) {
      _quizState = QuizState.answeredCorrect;
      _buddyMood = BuddyMood.celebrating;
    } else {
      _quizState = QuizState.answeredWrong;
    }
    notifyListeners();
  }

  void resetWrongAnswer() {
    _selectedAnswer = null;
    _quizState = QuizState.showing;
    notifyListeners();
  }

  void stopAndReset() {
    _tts.stop();
    _storyState = StoryState.idle;
    _quizState = QuizState.hidden;
    _buddyMood = BuddyMood.happy;
    _selectedAnswer = null;
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }
}
