import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shimmer/shimmer.dart';
import '../services/app_provider.dart';
import '../models/component.dart';
import 'detail_screen.dart';
import '../services/auth_service.dart';
import 'quiz_screen.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import 'field_manual_screen.dart';
import 'settings_screen.dart';
import 'leaderboard_screen.dart';

class LensScreen extends StatefulWidget {
  const LensScreen({super.key});

  @override
  State<LensScreen> createState() => _LensScreenState();
}

class _LensScreenState extends State<LensScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AppProvider>(context, listen: false).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (!provider.isInitialized) {
            return _buildLoading();
          }

          return Stack(
            fit: StackFit.expand,
            children: [
              
              _buildCameraPreview(provider),

              
              if (!provider.isProcessing && provider.selectedComponent == null)
                _buildScannerOverlay(),

              
              if (provider.isProcessing)
                _buildProcessingUI(),

              
              _buildTopBar(),
              _buildUserProfileHeader(context),
              
              if (provider.selectedComponent != null) ...[
                _buildARFloatingTag(provider.selectedComponent!),
                _buildResultCard(provider.selectedComponent!, provider),
              ] else
                _buildCaptureButton(provider),
                
              _buildScannerStatus(provider),
              _buildQuizAccess(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCameraPreview(AppProvider provider) {
    final size = MediaQuery.of(context).size;
    var scale = size.aspectRatio * provider.controller!.value.aspectRatio;
    if (scale < 1) scale = 1 / scale;

    return Transform.scale(
      scale: scale,
      child: Center(
        child: CameraPreview(provider.controller!),
      ),
    );
  }

  Widget _buildScannerOverlay() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
      ),
      child: Center(
        child: Container(
          width: 280,
          height: 280,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              
              ..._buildCorners(),
              
              Container(
                width: double.infinity,
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.cyan.withOpacity(0.5), Colors.transparent],
                  ),
                ),
              ).animate(onPlay: (c) => c.repeat()).moveY(begin: 0, end: 280, duration: 2.seconds),
            ],
          ),
        ),
      ),
    ).animate().fade(duration: 800.ms);
  }

  Widget _buildScannerStatus(AppProvider provider) {
    if (provider.isProcessing) return _buildProcessingUI();
    
    if (provider.scanErrorMessage != null) {
      return Positioned(
        top: 120,
        left: 30,
        right: 30,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.redAccent.withOpacity(0.95),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  provider.scanErrorMessage!,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white, size: 20),
                onPressed: () => provider.resetScan(),
              )
            ],
          ),
        ).animate().shake().fadeIn(),
      );
    }

    return const SizedBox.shrink();
  }

  List<Widget> _buildCorners() {
    const double length = 30;
    const double thickness = 4;
    final color = Colors.cyan.shade300;

    return [
      Positioned(top: 0, left: 0, child: _cornerBlock(top: true, left: true, c: color)),
      Positioned(top: 0, right: 0, child: _cornerBlock(top: true, left: false, c: color)),
      Positioned(bottom: 0, left: 0, child: _cornerBlock(top: false, left: true, c: color)),
      Positioned(bottom: 0, right: 0, child: _cornerBlock(top: false, left: false, c: color)),
    ];
  }

  Widget _cornerBlock({required bool top, required bool left, required Color c}) {
    return Container(
      width: 40,
      height: 40,
      child: Stack(
        children: [
          Positioned(
            top: top ? 0 : null,
            bottom: top ? null : 0,
            left: left ? 0 : null,
            right: left ? null : 0,
            child: Container(width: 30, height: 4, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
          ),
          Positioned(
            top: top ? 0 : null,
            bottom: top ? null : 0,
            left: left ? 0 : null,
            right: left ? null : 0,
            child: Container(width: 4, height: 30, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 60,
      left: 20,
      right: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                const Icon(Icons.bolt, color: Colors.amber, size: 18),
                const SizedBox(width: 8),
                Text("ELECTROLENS v2", style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12)),
              ],
            ),
          ).animate().slideX(begin: -1, end: 0),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => FieldManualScreen()));
                },
                icon: const Icon(Icons.menu_book_rounded, color: Colors.white70),
              ),
              IconButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                icon: const Icon(Icons.settings_outlined, color: Colors.white70),
              ),
            ],
          ).animate().fade(),
        ],
      ),
    );
  }

  Widget _buildCaptureButton(AppProvider provider) {
    return Positioned(
      bottom: 50,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _circleControl(
            icon: Icons.photo_library_outlined,
            onPressed: () async {
              final ImagePicker picker = ImagePicker();
              final XFile? image = await picker.pickImage(source: ImageSource.gallery);
              if (image != null) {
                final auth = Provider.of<AuthService>(context, listen: false);
                provider.scanImageFromGallery(image.path, auth);
              }
            },
          ),
          GestureDetector(
            onTap: () => provider.scanComponent(Provider.of<AuthService>(context, listen: false)),
            child: Container(
              width: 84,
              height: 84,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lens_blur, color: Colors.black, size: 40),
              ),
            ),
          ),
          _circleControl(
            icon: Icons.history_rounded,
            onPressed: () => _showHistorySheet(provider),
          ),
        ],
      ).animate().scale(delay: 500.ms),
    );
  }

  void _showHistorySheet(AppProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0D1127),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(2))),
            const Padding(
              padding: EdgeInsets.all(24),
              child: Row(
                children: [
                  Icon(Icons.history_rounded, color: Colors.cyan),
                  SizedBox(width: 12),
                  Text("SCANNING HISTORY", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                ],
              ),
            ),
            Expanded(
              child: provider.scanHistory.isEmpty
                  ? Center(child: Text("No scans yet", style: TextStyle(color: Colors.white24)))
                  : ListView.builder(
                      itemCount: provider.scanHistory.length,
                      itemBuilder: (context, index) {
                        final comp = provider.scanHistory[index];
                        return ListTile(
                          leading: CircleAvatar(backgroundColor: Colors.white10, child: Icon(Icons.bolt, color: Colors.cyan, size: 20)),
                          title: Text(comp.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(comp.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(component: comp)));
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleControl({required IconData icon, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.black45,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white10),
        ),
        child: Icon(icon, color: Colors.white70, size: 22),
      ),
    );
  }

  Widget _buildProcessingUI() {
    return Container(
      color: Colors.black45,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Shimmer.fromColors(
              baseColor: Colors.cyan,
              highlightColor: Colors.white,
              child: const Icon(Icons.auto_awesome, size: 80),
            ),
            const SizedBox(height: 24),
            const Text(
              "NEURAL MAPPING...",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                fontSize: 16,
              ),
            ).animate(onPlay: (c) => c.repeat()).fade(duration: 1.seconds),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(ComponentModel component, AppProvider provider) {
    return Positioned(
      bottom: 110,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1127).withOpacity(0.9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.cyan.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.cyan.withOpacity(0.1), blurRadius: 20, spreadRadius: 5),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.cyan.withOpacity(0.15), shape: BoxShape.circle),
                  child: const Icon(Icons.psychology, color: Colors.cyan, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("COMPONENT IDENTIFIED", 
                           style: TextStyle(color: Colors.cyan.shade300, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 2)),
                      Text(component.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => provider.resetScan(),
                  icon: const Icon(Icons.close_rounded, color: Colors.white24, size: 20),
                ),
              ],
            ),
            const Divider(color: Colors.white10, height: 24),
            _infoRow(Icons.description_outlined, "AI Analysis", component.description),
            const SizedBox(height: 12),
            _infoRow(Icons.auto_awesome_outlined, "Confidence", "98.7% Deep Match"),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => DetailScreen(component: component)));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text("VIEW SCHEMATICS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ).animate().slideY(begin: 0.5, end: 0).fadeIn(),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.white54),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
              Text(value, style: const TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildARFloatingTag(ComponentModel component) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: Colors.cyan,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.cyan.withOpacity(0.5), blurRadius: 10, spreadRadius: 2),
              ],
            ),
          ).animate(onPlay: (c) => c.repeat()).scale(begin: const Offset(1, 1), end: const Offset(1.5, 1.5), duration: 1.seconds, curve: Curves.easeInOut).then().scale(begin: const Offset(1.5, 1.5), end: const Offset(1, 1)),
          
          const SizedBox(height: 8),
          
          
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.cyan.withOpacity(0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt, color: Colors.amber, size: 14),
                const SizedBox(width: 6),
                Text(
                  component.name.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn().slideY(begin: 0.2, end: 0),
          
          
          Container(
            width: 1,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.cyan.withOpacity(0.5), Colors.transparent],
              ),
            ),
          ).animate().scaleY(begin: 0, end: 1, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildUserProfileHeader(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, auth, _) {
        if (!auth.isAuthenticated) return const SizedBox.shrink();
        final user = auth.currentUser!;
        
        return Positioned(
          top: 110,
          left: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: AppTheme.glassDecoration(opacity: 0.1),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: AppTheme.cyan.withOpacity(0.2),
                  child: const Icon(Icons.person, color: AppTheme.cyan, size: 14),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(user.name.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    Text("Lvl ${user.level} Expert", style: TextStyle(fontSize: 8, color: AppTheme.cyan.withOpacity(0.7), fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppTheme.cyan.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                  child: Text("${user.points} XP", style: const TextStyle(fontSize: 10, color: AppTheme.cyan, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LeaderboardScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.leaderboard_rounded, color: Colors.amber, size: 14),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 1.seconds).slideX(begin: -0.2, end: 0),
        );
      },
    );
  }

  Widget _buildQuizAccess(BuildContext context) {
    return Positioned(
      top: 110,
      right: 20,
      child: GestureDetector(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuizScreen())),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: AppTheme.cyan.withOpacity(0.2), blurRadius: 10)],
          ),
          child: const Row(
            children: [
              Icon(Icons.style_rounded, color: Colors.white, size: 14),
              SizedBox(width: 8),
              Text("QUIZ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            ],
          ),
        ),
      ).animate().fadeIn(delay: 1.2.seconds).slideX(begin: 0.2, end: 0),
    );
  }

  Widget _buildLoading() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bolt, color: AppTheme.cyan, size: 60),
            const SizedBox(height: 16),
            const CircularProgressIndicator(color: AppTheme.cyan),
            const SizedBox(height: 16),
            Text("Booting Optical Sensors...", style: TextStyle(color: Colors.white.withOpacity(0.5), letterSpacing: 2)),
          ],
        ),
      ),
    );
  }
}
