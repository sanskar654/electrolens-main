import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/app_provider.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: const ElectroLensApp(),
    ),
  );
}

class ElectroLensApp extends StatelessWidget {
  const ElectroLensApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ElectroLens',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashGate(),
    );
  }
}


class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashDone) {
      return const SplashScreen();
    }

    return Consumer<AuthService>(
      builder: (context, auth, _) {
        if (auth.isLoading) return const SplashScreen();
        return auth.isAuthenticated
            ? const HomeScreen()
            : const AuthScreen();
      },
    );
  }
}


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepBlue,
      body: Stack(
        children: [

          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                color: AppTheme.cyan.withOpacity(0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: AppTheme.purple.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                _buildLogo(),

                const SizedBox(height: 28),


                const Text(
                  'ELECTROLENS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),

                const SizedBox(height: 6),

                Text(
                  'AI-Powered Component Scanner',
                  style: TextStyle(
                    color: AppTheme.cyan.withOpacity(0.7),
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ).animate().fadeIn(delay: 550.ms),

                const SizedBox(height: 48),


                _buildLoadingDots(),

                const SizedBox(height: 16),

                Text(
                  'Initializing Neural Engine...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 11,
                    letterSpacing: 1.5,
                  ),
                ).animate().fadeIn(delay: 800.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Stack(
      alignment: Alignment.center,
      children: [

        AnimatedBuilder(
          animation: _ringController,
          builder: (_, __) => Transform.rotate(
            angle: _ringController.value * 6.2832,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    AppTheme.cyan.withOpacity(0.8),
                    AppTheme.purple.withOpacity(0.8),
                    AppTheme.cyan.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
        ),

        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                  color: AppTheme.cyan.withOpacity(0.35), blurRadius: 20),
            ],
          ),
          child: const Icon(Icons.bolt, color: Colors.black, size: 38),
        ).animate().scale(
            duration: 600.ms,
            curve: Curves.easeOutBack,
            begin: const Offset(0.5, 0.5),
            end: const Offset(1, 1)),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildLoadingDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppTheme.cyan,
              shape: BoxShape.circle,
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fade(
                delay: Duration(milliseconds: i * 200),
                duration: const Duration(milliseconds: 500),
              )
              .scale(
                begin: const Offset(0.5, 0.5),
                end: const Offset(1.3, 1.3),
                delay: Duration(milliseconds: i * 200),
                duration: const Duration(milliseconds: 500),
              ),
        );
      }),
    ).animate().fadeIn(delay: 700.ms);
  }
}
