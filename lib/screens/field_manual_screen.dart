import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../models/component.dart';
import '../utils/component_data.dart';
import '../theme/app_theme.dart';
import 'detail_screen.dart';
import 'quiz_screen.dart';

class FieldManualScreen extends StatefulWidget {
  const FieldManualScreen({super.key});

  @override
  State<FieldManualScreen> createState() => _FieldManualScreenState();
}

class _FieldManualScreenState extends State<FieldManualScreen> {
  String _searchQuery = "";
  late List<ComponentModel> _filteredComponents;

  @override
  void initState() {
    super.initState();
    _filteredComponents = ComponentData.components;
  }

  void _filterComponents(String query) {
    setState(() {
      _searchQuery = query;
      _filteredComponents = ComponentData.components.where((c) {
        return c.name.toLowerCase().contains(query.toLowerCase()) ||
               c.description.toLowerCase().contains(query.toLowerCase()) ||
               c.keywords.any((k) => k.toLowerCase().contains(query.toLowerCase()));
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepBlue,
      appBar: AppBar(
        title: const Text("FIELD MANUAL"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBox(),
          Expanded(
            child: _filteredComponents.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: _filteredComponents.length,
                    itemBuilder: (context, index) {
                      final comp = _filteredComponents[index];
                      return _buildComponentCard(comp, index);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.cardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.05)),
            ),
            child: TextField(
              onChanged: _filterComponents,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search components (e.g. 'Servo', 'WiFi')",
                hintStyle: const TextStyle(color: Colors.white24, fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: AppTheme.cyan, size: 20),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
        ),
        _buildQuizBanner(),
      ],
    ).animate().fadeIn().slideY(begin: -0.2, end: 0);
  }

  Widget _buildQuizBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen())),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.cyan, AppTheme.purple]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.black),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("MASTERY QUIZ", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                    Text("Test your hardware knowledge!", style: TextStyle(color: Colors.black54, fontSize: 11)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.black26, size: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComponentCard(ComponentModel component, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.cyan.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_getIconForComponent(component.id), color: AppTheme.cyan, size: 24),
        ),
        title: Text(
          component.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          component.description,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white38, fontSize: 12),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white10, size: 14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DetailScreen(component: component)),
          );
        },
      ),
    ).animate().fadeIn(delay: (index * 50).ms).slideX(begin: 0.1, end: 0);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          const Text("No components found matching your search.", style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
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
