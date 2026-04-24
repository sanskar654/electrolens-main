import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/quiz_model.dart';
import '../models/quiz_attempt.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'quiz_results_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int? _selectedTestNumber;
  int _currentIndex = 0;
  int _score = 0;
  int _correctCount = 0;
  bool _isAnswered = false;
  int? _selectedIdx;
  
  final int _questionsPerTest = 10;
  final List<QuizModel> _sessionQuestions = [];
  final Map<String, bool> _questionResults = {};

  void _startTest(int testNumber) {
    setState(() {
      _selectedTestNumber = testNumber;
      _currentIndex = 0;
      _score = 0;
      _correctCount = 0;
      _isAnswered = false;
      _selectedIdx = null;
      _sessionQuestions.clear();
      _questionResults.clear();

      
      int startIdx = (testNumber - 1) * _questionsPerTest;
      int endIdx = startIdx + _questionsPerTest;
      
      
      if (startIdx < QuizModel.electronicQuizzes.length) {
        final batch = QuizModel.electronicQuizzes.sublist(
          startIdx, 
          endIdx.clamp(0, QuizModel.electronicQuizzes.length)
        );
        
        final uniqueBatch = batch.toSet().toList()..shuffle();
        _sessionQuestions.addAll(uniqueBatch);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedTestNumber == null) {
      return _buildTestSelection();
    }

    if (_sessionQuestions.isEmpty) {
       return const Scaffold(backgroundColor: AppTheme.deepBlue, body: Center(child: Text("Test Not Available Yet")));
    }
    
    final quiz = _sessionQuestions[_currentIndex];
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("TEST $_selectedTestNumber: Q${_currentIndex + 1}"),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                "XP: $_score",
                style: const TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          _cyberBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  _progressBar(),
                  const SizedBox(height: 40),
                  _questionCard(quiz),
                  const SizedBox(height: 32),
                  Expanded(
                    child: ListView.builder(
                      itemCount: quiz.options.length,
                      itemBuilder: (context, index) => _optionButton(quiz, index),
                    ),
                  ),
                  _feedbackSection(quiz),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestSelection() {
    final userAttempts = Provider.of<AuthService>(context).currentUser?.quizAttempts ?? [];
    
    return Scaffold(
      backgroundColor: AppTheme.deepBlue,
      appBar: AppBar(title: const Text("QUIZ SECTOR")),
      body: Stack(
        children: [
          _cyberBackground(),
          GridView.builder(
            padding: const EdgeInsets.all(24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: 10, 
            itemBuilder: (context, index) {
              int testNo = index + 1;
              bool isCompleted = userAttempts.any((a) => a.testId == "TEST_$testNo");
              
              return GestureDetector(
                onTap: () => _startTest(testNo),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.glassDecoration(opacity: index == 0 ? 0.15 : 0.05).copyWith(
                    border: Border.all(color: index == 0 ? AppTheme.cyan.withOpacity(0.5) : Colors.white10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppTheme.cyan.withOpacity(0.1), shape: BoxShape.circle),
                        child: Icon(
                          isCompleted ? Icons.verified : Icons.rocket_launch, 
                          color: isCompleted ? Colors.greenAccent : AppTheme.cyan, 
                          size: 32
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text("TEST $testNo", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 4),
                      Text(
                        isCompleted ? "RETRY FOR XP" : "10 QUESTIONS",
                        style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 1),
                      ),
                    ],
                  ),
                ),
              ).animate().fadeIn(delay: (index * 50).ms).scale();
            },
          ),
        ],
      ),
    );
  }

  Widget _progressBar() {
    return Column(
      children: [
        LinearProgressIndicator(
          value: (_currentIndex + 1) / _questionsPerTest,
          minHeight: 8,
          borderRadius: BorderRadius.circular(10),
          backgroundColor: Colors.white.withOpacity(0.05),
          valueColor: const AlwaysStoppedAnimation(AppTheme.cyan),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("DATA LINK: READY", style: TextStyle(color: AppTheme.cyan.withOpacity(0.5), fontSize: 10, letterSpacing: 2)),
            Text("${_currentIndex + 1}/$_questionsPerTest", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
      ],
    ).animate().fadeIn();
  }

  Widget _questionCard(QuizModel quiz) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: AppTheme.glassDecoration(opacity: 0.1),
      child: Column(
        children: [
          const Icon(Icons.help_center_outlined, color: AppTheme.cyan, size: 40),
          const SizedBox(height: 24),
          Text(
            quiz.question,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.4),
          ),
        ],
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
  }

  Widget _optionButton(QuizModel quiz, int index) {
    bool isCorrect = index == quiz.correctAnswerIndex;
    bool isSelected = index == _selectedIdx;
    
    Color border = Colors.white.withOpacity(0.1);
    if (_isAnswered) {
      if (isCorrect) border = Colors.greenAccent;
      else if (isSelected) border = Colors.redAccent;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: _isAnswered ? null : () => _handleAnswer(index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.cyan.withOpacity(0.1) : AppTheme.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border, width: isSelected || (_isAnswered && isCorrect) ? 2 : 1),
          ),
          child: Row(
            children: [
              Text(
                String.fromCharCode(65 + index),
                style: TextStyle(
                  color: isSelected ? AppTheme.cyan : Colors.white38,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  quiz.options[index],
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              if (_isAnswered && isCorrect) 
                const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
              if (_isAnswered && isSelected && !isCorrect)
                const Icon(Icons.cancel, color: Colors.redAccent, size: 20),
            ],
          ),
        ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1, end: 0),
      ),
    );
  }

  Widget _feedbackSection(QuizModel quiz) {
    if (!_isAnswered) return const SizedBox.shrink();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassDecoration(opacity: 0.05),
          child: Column(
            children: [
              Text(
                "PROTOCOL INFO:",
                style: TextStyle(color: AppTheme.cyan.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
              const SizedBox(height: 8),
              Text(quiz.explanation, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Colors.white70)),
            ],
          ),
        ).animate().fadeIn().moveY(begin: 20, end: 0),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(16)),
          child: ElevatedButton(
            onPressed: _nextQuestion,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
            child: Text(
              _currentIndex == _sessionQuestions.length - 1 ? "RETRIEVE REWARDS" : "NEXT LEVEL",
              style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
          ),
        ).animate().fadeIn(delay: 400.ms).scale(duration: 400.ms),
      ],
    );
  }

  void _handleAnswer(int index) {
    final quiz = _sessionQuestions[_currentIndex];
    bool isCorrect = index == quiz.correctAnswerIndex;
    
    setState(() {
      _selectedIdx = index;
      _isAnswered = true;
      _questionResults[quiz.id] = isCorrect;
      if (isCorrect) {
        _score += 100;
        _correctCount++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _sessionQuestions.length - 1) {
      setState(() {
        _currentIndex++;
        _isAnswered = false;
        _selectedIdx = null;
      });
    } else {
      _finishTest();
    }
  }

  void _finishTest() {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    
    List<String> strong = [];
    List<String> weak = [];
    
    for (var quiz in _sessionQuestions) {
      String concept = quiz.question.split(' ').last.replaceAll('?', '');
      if (_questionResults[quiz.id] == true) strong.add(concept);
      else weak.add(concept);
    }
    
    final attempt = QuizAttempt(
      testId: "TEST_$_selectedTestNumber",
      date: DateTime.now(),
      score: _score,
      totalQuestions: _sessionQuestions.length,
      correctAnswers: _correctCount,
      questionResults: _questionResults,
      weakConcepts: weak.take(3).toList(),
      strongConcepts: strong.take(3).toList(),
    );

    authService.addPoints(_score);
    authService.addQuizRecord(attempt);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => QuizResultsScreen(attempt: attempt)),
    );
  }

  Widget _cyberBackground() {
    return Container(
      decoration: const BoxDecoration(color: AppTheme.deepBlue),
      child: Stack(
        children: [
          Positioned(
            top: 100,
            left: -50,
            child: Container(width: 200, height: 200, decoration: BoxDecoration(color: AppTheme.cyan.withOpacity(0.05), shape: BoxShape.circle)),
          ),
          Positioned(
            bottom: 100,
            right: -50,
            child: Container(width: 300, height: 300, decoration: BoxDecoration(color: AppTheme.purple.withOpacity(0.05), shape: BoxShape.circle)),
          ),
        ],
      ),
    );
  }
}
