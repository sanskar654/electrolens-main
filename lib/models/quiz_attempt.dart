import 'user_profile.dart';

class QuizAttempt {
  final String testId;
  final DateTime date;
  final int score;
  final int totalQuestions;
  final int correctAnswers;
  final Map<String, bool> questionResults; // questionId -> isCorrect
  final List<String> weakConcepts;
  final List<String> strongConcepts;

  QuizAttempt({
    required this.testId,
    required this.date,
    required this.score,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.questionResults,
    required this.weakConcepts,
    required this.strongConcepts,
  });

  double get accuracy => (correctAnswers / totalQuestions) * 100;

  Map<String, dynamic> toJson() => {
    'testId': testId,
    'date': date.toIso8601String(),
    'score': score,
    'totalQuestions': totalQuestions,
    'correctAnswers': correctAnswers,
    'questionResults': questionResults,
    'weakConcepts': weakConcepts,
    'strongConcepts': strongConcepts,
  };

  factory QuizAttempt.fromJson(Map<String, dynamic> json) => QuizAttempt(
    testId: json['testId'],
    date: DateTime.parse(json['date']),
    score: json['score'],
    totalQuestions: json['totalQuestions'],
    correctAnswers: json['correctAnswers'],
    questionResults: Map<String, bool>.from(json['questionResults']),
    weakConcepts: List<String>.from(json['weakConcepts']),
    strongConcepts: List<String>.from(json['strongConcepts']),
  );
}
