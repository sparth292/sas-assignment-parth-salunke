import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:mobile_app_developer_challenge_parth/main.dart';
import 'package:mobile_app_developer_challenge_parth/models/quiz_model.dart';
import 'package:mobile_app_developer_challenge_parth/providers/story_provider.dart';

void main() {
  testWidgets('Story Buddy app renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => StoryProvider(),
        child: const PebloApp(),
      ),
    );

    expect(find.text('Peblo'), findsOneWidget);
    expect(find.text('Read Me a Story'), findsOneWidget);
    expect(find.text('Pip and the Whispering Woods'), findsOneWidget);
  });

  test('QuizModel fromJson parses correctly', () {
    final json = {
      'question': 'Test question?',
      'options': ['A', 'B', 'C', 'D'],
      'answer': 'A',
    };

    final quiz = QuizModel.fromJson(json);
    expect(quiz.question, 'Test question?');
    expect(quiz.options.length, 4);
    expect(quiz.answer, 'A');
  });

  test('QuizModel handles varying option counts', () {
    final json3 = {
      'question': 'Q?',
      'options': ['X', 'Y', 'Z'],
      'answer': 'X',
    };
    final json5 = {
      'question': 'Q?',
      'options': ['A', 'B', 'C', 'D', 'E'],
      'answer': 'E',
    };

    final quiz3 = QuizModel.fromJson(json3);
    expect(quiz3.options.length, 3);

    final quiz5 = QuizModel.fromJson(json5);
    expect(quiz5.options.length, 5);
  });
}
