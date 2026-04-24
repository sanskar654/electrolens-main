import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/component.dart';
import '../theme/app_theme.dart';

import 'interactive_lab_screen.dart';

class DetailScreen extends StatelessWidget {
  final ComponentModel component;

  const DetailScreen({super.key, required this.component});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepBlue,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildSpecSection(),
                  const SizedBox(height: 32),
                  _buildApplicationsSection(),
                  const SizedBox(height: 32),
                  _buildLearningSection(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppTheme.deepBlue,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.cyan.withOpacity(0.2),
                    AppTheme.deepBlue,
                  ],
                ),
              ),
            ),
            
            Center(
              child: Hero(
                tag: component.id,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.cyan.withOpacity(0.1),
                        blurRadius: 30,
                        spreadRadius: 10,
                      )
                    ],
                  ),
                  child: Icon(
                    _getIconForComponent(component.id),
                    size: 80,
                    color: AppTheme.cyan,
                  ),
                ),
              ),
            ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "CLASSIFICATION",
              style: TextStyle(
                color: AppTheme.cyan,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.verified, color: Colors.green, size: 14),
                  SizedBox(width: 4),
                  Text("VERIFIED BY AI", style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 8),
        Text(
          component.name,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: -1),
        ).animate().slideX(begin: 0.1, end: 0, duration: 400.ms),
        const SizedBox(height: 12),
        Text(
          component.description,
          style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  Widget _buildSpecSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("TECHNICAL SPECIFICATIONS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white54, fontSize: 12, letterSpacing: 1)),
          const SizedBox(height: 20),
          _specItem(Icons.bolt, "Voltage", component.voltage),
          const Divider(height: 32, color: Colors.white10),
          _specItem(Icons.tag, "Identifiers", component.keywords.join(', ')),
          if (component.tutorial != null) ...[
            const Divider(height: 32, color: Colors.white10),
            _specItem(Icons.info_outline, "Usage Note", component.tutorial!),
          ],
        ],
      ),
    ).animate().slideY(begin: 0.1, end: 0, delay: 500.ms);
  }

  Widget _specItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppTheme.cyan.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppTheme.cyan, size: 18),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white38, fontSize: 11)),
              Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildApplicationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("IDEAL APPLICATIONS", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white54, fontSize: 12, letterSpacing: 1)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: component.applications.map((app) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.purple.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.purple.withOpacity(0.2)),
            ),
            child: Text(app, style: TextStyle(color: AppTheme.purple, fontSize: 13, fontWeight: FontWeight.bold)),
          )).toList(),
        ),
      ],
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildLearningSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.cyan, AppTheme.purple],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.psychology, color: Colors.black, size: 24),
              SizedBox(width: 12),
              Text("LEARNING MODE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 16),
          if (component.pinDiagram != null) ...[
            const Text("PIN ARCHITECTURE", style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1)),
            const SizedBox(height: 4),
            Text(component.pinDiagram!, style: const TextStyle(color: Colors.black, fontSize: 14)),
            const SizedBox(height: 16),
          ],
          if (component.circuitExample != null) ...[
            const Text("PRACTICAL EXERCISE", style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1)),
            const SizedBox(height: 4),
            Text(component.circuitExample!, style: const TextStyle(color: Colors.black, fontSize: 14)),
            const SizedBox(height: 20),
          ],
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InteractiveLabScreen(component: component),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
            child: Text("ACCESS INTERACTIVE LAB", style: TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ).animate().slideY(begin: 0.2, end: 0, delay: 700.ms);
  }

  IconData _getIconForComponent(String id) {
    if (id.contains('arduino')) return FontAwesomeIcons.microchip;
    if (id.contains('motor')) return FontAwesomeIcons.gears;
    if (id.contains('sensor')) return FontAwesomeIcons.eye;
    if (id.contains('led')) return FontAwesomeIcons.lightbulb;
    if (id.contains('display')) return FontAwesomeIcons.tv;
    return FontAwesomeIcons.cube;
  }
}
