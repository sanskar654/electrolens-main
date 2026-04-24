import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../models/user_profile.dart';
import 'lens_screen.dart';
import 'field_manual_screen.dart';
import 'quiz_screen.dart';
import 'leaderboard_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.deepBlue,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _buildTopBar(context, auth),
                  const SizedBox(height: 32),
                  _buildHero(),
                  const SizedBox(height: 32),
                  _buildAnalyzeButton(context),
                  const SizedBox(height: 28),
                  _buildHowItWorks(),
                  const SizedBox(height: 28),
                  _buildUserCard(auth, user),
                  const SizedBox(height: 28),
                  _buildGraph(auth, user),
                  const SizedBox(height: 28),
                  _buildQuickGrid(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildBackground() {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -80,
          child: AnimatedBuilder(
            animation: _pulseController,
            builder: (_, __) => Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                color: AppTheme.cyan
                    .withOpacity(0.06 + _pulseController.value * 0.03),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 250,
          left: -60,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              color: AppTheme.purple.withOpacity(0.07),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  
  Widget _buildTopBar(BuildContext context, AuthService auth) {
    final firstName =
        auth.currentUser?.name.split(' ')[0] ?? 'Explorer';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                      color: AppTheme.cyan.withOpacity(0.35), blurRadius: 10),
                ],
              ),
              child:
                  const Icon(Icons.bolt, color: Colors.black, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ELECTROLENS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.5,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'AI Component Scanner',
                  style: TextStyle(
                    fontSize: 9,
                    color: AppTheme.cyan.withOpacity(0.7),
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ],
        ).animate().fadeIn().slideX(begin: -0.15, end: 0),
        Row(
          children: [
            Text(
              'Hi, $firstName 👋',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen())),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(10),
                  border:
                      Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: const Icon(Icons.settings_outlined,
                    color: Colors.white60, size: 18),
              ),
            ),
          ],
        ).animate().fadeIn(delay: 150.ms).slideX(begin: 0.15, end: 0),
      ],
    );
  }

  
  Widget _buildHero() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppTheme.cyan.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: AppTheme.cyan.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppTheme.cyan,
                  shape: BoxShape.circle,
                ),
              ).animate(onPlay: (c) => c.repeat(reverse: true))
                  .fade(duration: 900.ms),
              const SizedBox(width: 8),
              const Text(
                'NEURAL AI  ⚡  v2.0',
                style: TextStyle(
                  color: AppTheme.cyan,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms),

        const SizedBox(height: 14),

        
        const Text(
          'Scan & Master\nElectronics',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            height: 1.2,
            color: Colors.white,
          ),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.15, end: 0),

        const SizedBox(height: 10),

        Text(
          'Point your camera at any component — resistors, sensors, microcontrollers — our AI identifies it instantly!',
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 13,
            height: 1.6,
          ),
        ).animate().fadeIn(delay: 420.ms),

        const SizedBox(height: 24),

        
        _buildScanCard(),
      ],
    );
  }

  Widget _buildScanCard() {
    return Container(
      width: double.infinity,
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.03),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Stack(
        children: [
          
          Positioned(
            top: 20,
            left: 0,
            right: 0,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _tag('⚡ Instant ID', AppTheme.cyan),
                    const SizedBox(width: 8),
                    _tag('📡 Sensors', AppTheme.purple),
                    const SizedBox(width: 8),
                    _tag('🏆 Earn XP', Colors.amber),
                    const SizedBox(width: 8),
                    _tag('📚 Guides', AppTheme.accent),
                  ],
                ),
              ),
            ),
          ),

          
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (_, __) => Container(
                    width: 56 + _pulseController.value * 6,
                    height: 56 + _pulseController.value * 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.cyan.withOpacity(
                            0.3 + _pulseController.value * 0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(Icons.center_focus_strong,
                        color: AppTheme.cyan, size: 26),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'AI READY',
                  style: TextStyle(
                    color: AppTheme.cyan.withOpacity(0.8),
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).scale(
        begin: const Offset(0.97, 0.97), end: const Offset(1, 1));
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  
  Widget _buildAnalyzeButton(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (_) => const LensScreen())),
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (_, child) => Container(
          width: double.infinity,
          height: 72,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.cyan, AppTheme.purple],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppTheme.cyan.withOpacity(
                    0.25 + _pulseController.value * 0.15),
                blurRadius: 18 + _pulseController.value * 8,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.document_scanner_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ANALYZE COMPONENT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Camera scan or upload from gallery',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded,
                  color: Colors.white70, size: 16),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1, end: 0);
  }

  
  Widget _buildHowItWorks() {
    final steps = [
      (Icons.camera_alt_outlined, AppTheme.cyan, 'Point & Scan',
          'Aim at any electronic component'),
      (Icons.auto_awesome_outlined, AppTheme.purple, 'AI Identifies',
          'Neural AI recognizes it in seconds'),
      (Icons.menu_book_outlined, Colors.amber, 'Learn Details',
          'Pin diagrams, uses & project ideas'),
      (Icons.emoji_events_outlined, AppTheme.accent, 'Earn XP',
          'Quiz, level up and hit the leaderboard'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('HOW IT WORKS'),
        const SizedBox(height: 14),
        ...steps.asMap().entries.map((e) {
          final i = e.key;
          final (icon, color, title, sub) = e.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: Colors.white.withOpacity(0.06)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sub,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.45),
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate()
                .fadeIn(delay: Duration(milliseconds: 700 + i * 80))
                .slideX(begin: 0.08, end: 0),
          );
        }),
      ],
    );
  }

  
  Widget _buildUserCard(AuthService auth, UserProfile? user) {
    if (user == null) return const SizedBox.shrink();
    
    final xp = user.points;
    final level = user.level;
    final xpNext = auth.getXpForNextLevel(level);
    final progress = (xp / xpNext).clamp(0.0, 1.0);
    final rank = auth.getRank(user.id);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _statBox('⚡', 'Level', '$level', AppTheme.cyan),
              const SizedBox(width: 10),
              _statBox('🏆', 'Rank', '#$rank', Colors.amber),
              const SizedBox(width: 10),
              _statBox('💎', 'XP', '$xp', AppTheme.purple),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Next Level',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.45),
                    fontSize: 11),
              ),
              Text(
                '$xp / $xpNext XP',
                style: const TextStyle(
                    color: AppTheme.cyan,
                    fontSize: 11,
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.07),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppTheme.cyan),
              minHeight: 6,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1100.ms).slideY(begin: 0.08, end: 0);
  }

  Widget _statBox(
      String emoji, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 15,
                    fontWeight: FontWeight.bold)),
            Text(label,
                style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 9,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  
  Widget _buildGraph(AuthService auth, UserProfile? user) {
    if (user == null) return const SizedBox.shrink();

    final history = auth.getCumulativeXpHistory();
    List<FlSpot> spots = [];

    if (history.isEmpty) {
      spots = List.generate(6, (i) => FlSpot(i.toDouble(), 0));
    } else {
      
      
      
      final displayItems = history.length > 7 ? history.sublist(history.length - 7) : history;
      
      for (int i = 0; i < displayItems.length; i++) {
        spots.add(FlSpot(i.toDouble(), displayItems[i].value.toDouble()));
      }
      
      
      
    }

    final currentMaxY = spots.isEmpty ? 100.0 : spots.map((e) => e.y).reduce((a, b) => a > b ? a : b);
    final currentMinY = spots.isEmpty ? 0.0 : spots.map((e) => e.y).reduce((a, b) => a < b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _sectionLabel('MASTERY PROGRESS'),
            Icon(Icons.trending_up, color: AppTheme.cyan.withOpacity(0.4), size: 18),
          ],
        ),
        const SizedBox(height: 6),
        Text('Cumulative XP trajectory', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10)),
        const SizedBox(height: 14),
        Container(
          height: 180,
          padding: const EdgeInsets.only(top: 24, bottom: 10, left: 10, right: 24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: currentMaxY < 100 ? 50 : currentMaxY / 4,
                getDrawingHorizontalLine: (value) {
                  return FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1);
                },
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: 1,
                    getTitlesWidget: (val, meta) {
                      int idx = val.toInt();
                      if (history.isEmpty || idx < 0) return const SizedBox.shrink();
                      
                      final displayItems = history.length > 7 ? history.sublist(history.length - 7) : history;
                      if (idx >= displayItems.length) return const SizedBox.shrink();
                      
                      final date = displayItems[idx].key;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          "${date.day}/${date.month}",
                          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 8),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (val, meta) {
                      if (val == 0) return const Text('');
                      String text = val >= 1000 ? '${(val / 1000).toStringAsFixed(1)}k' : val.toInt().toString();
                      return Text(
                        text,
                        style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9),
                        textAlign: TextAlign.center,
                      );
                    },
                  ),
                ),
              ),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (spot) => AppTheme.deepBlue.withOpacity(0.9),
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      return LineTooltipItem(
                        'Total XP: ${spot.y.toInt()}',
                        const TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.bold, fontSize: 12),
                      );
                    }).toList();
                  },
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: spots.length > 1 ? spots.length - 1.toDouble() : 5,
              minY: (currentMinY - 100).clamp(0, double.infinity),
              maxY: currentMaxY + (currentMaxY * 0.2).clamp(100, double.infinity),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: AppTheme.cyan,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                      radius: 3,
                      color: AppTheme.cyan,
                      strokeWidth: 1,
                      strokeColor: Colors.white,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.cyan.withOpacity(0.2),
                        AppTheme.cyan.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: 1000.ms).slideY(begin: 0.1, end: 0),
      ],
    );
  }

  
  Widget _buildQuickGrid(BuildContext context) {
    final items = [
      (Icons.rocket_launch_rounded, 'Test Knowledge', AppTheme.cyan,
          () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const QuizScreen()))),
      (Icons.auto_stories_rounded, 'Component Wiki', AppTheme.purple,
          () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const FieldManualScreen()))),
      (Icons.emoji_events_rounded, 'Global Ranks', Colors.amber,
          () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const LeaderboardScreen()))),
      (Icons.tune_rounded, 'Preferences', Colors.white38,
          () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()))),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('QUICK ACTIONS'),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.3,
          children: items.asMap().entries.map((e) {
            final i = e.key;
            final (icon, label, color, onTap) = e.value;
            return GestureDetector(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.06),
                      Colors.white.withOpacity(0.02),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: color.withOpacity(0.3), width: 1.5),
                  boxShadow: [
                    BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
                  ]
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 8)],
                      ),
                      child: Icon(icon, color: color, size: 28),
                    ),
                    const Spacer(),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ).animate()
                  .fadeIn(delay: Duration(milliseconds: 1200 + i * 70))
                  .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), curve: Curves.easeOutBack),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 16,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}
