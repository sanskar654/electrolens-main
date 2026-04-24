import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/quiz_attempt.dart';
import '../theme/app_theme.dart';

class QuizResultsScreen extends StatelessWidget {
  final QuizAttempt attempt;

  const QuizResultsScreen({super.key, required this.attempt});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepBlue,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  _header(),
                  const SizedBox(height: 32),
                  _statsRow(),
                  const SizedBox(height: 32),
                  _accuracyChart(),
                  const SizedBox(height: 32),
                  _conceptFeedback(),
                  const SizedBox(height: 48),
                  _actionButton(context),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Column(
      children: [
        const Icon(Icons.analytics_outlined, color: AppTheme.cyan, size: 48),
        const SizedBox(height: 12),
        const Text(
          "MISSION ANALYSIS",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 3),
        ).animate().fadeIn().slideY(begin: 0.2, end: 0),
        Text(
          "Test ID: ${attempt.testId}",
          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10, letterSpacing: 2),
        ),
      ],
    );
  }

  Widget _statsRow() {
    return Row(
      children: [
        _statBox("CORRECT", "${attempt.correctAnswers}/${attempt.totalQuestions}", Colors.greenAccent),
        const SizedBox(width: 16),
        _statBox("SCORE", "+${attempt.score}", AppTheme.cyan),
        const SizedBox(width: 16),
        _statBox("ACCURACY", "${attempt.accuracy.toInt()}%", Colors.amber),
      ],
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _statBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: AppTheme.glassDecoration(opacity: 0.05).copyWith(
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _accuracyChart() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.glassDecoration(opacity: 0.1),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: PieChart(
              PieChartData(
                sectionsSpace: 0,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    value: attempt.correctAnswers.toDouble(),
                    color: Colors.greenAccent,
                    radius: 20,
                    showTitle: false,
                  ),
                  PieChartSectionData(
                    value: (attempt.totalQuestions - attempt.correctAnswers).toDouble(),
                    color: Colors.redAccent.withOpacity(0.3),
                    radius: 12,
                    showTitle: false,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _chartLegend("Correct Hits", Colors.greenAccent),
                const SizedBox(height: 12),
                _chartLegend("System Misses", Colors.redAccent.withOpacity(0.3)),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _chartLegend(String label, Color color) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _conceptFeedback() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("NEURAL FEEDBACK", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, fontSize: 12)),
        const SizedBox(height: 16),
        if (attempt.strongConcepts.isNotEmpty) ...[
          _feedbackItem(Icons.verified, "DOMINATED CONCEPTS", attempt.strongConcepts.join(", "), Colors.greenAccent),
          const SizedBox(height: 16),
        ],
        if (attempt.weakConcepts.isNotEmpty) 
          _feedbackItem(Icons.warning_amber_rounded, "CALIBRATION NEEDED", attempt.weakConcepts.join(", "), Colors.orangeAccent),
      ],
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _feedbackItem(IconData icon, String title, String data, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(data, style: const TextStyle(fontSize: 13, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(16)),
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
        child: const Text("CLOSE REPORT", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
      ),
    );
  }

  Widget _buildBackground() {
    return Stack(
      children: [
        Positioned(
          top: -50,
          right: -50,
          child: Container(width: 250, height: 250, decoration: BoxDecoration(color: AppTheme.cyan.withOpacity(0.05), shape: BoxShape.circle)),
        ),
      ],
    );
  }
}
