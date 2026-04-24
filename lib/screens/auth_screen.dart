import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          
          Positioned(
            top: -100,
            right: -100,
            child: _blob(AppTheme.cyan.withOpacity(0.15), 300),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: _blob(AppTheme.purple.withOpacity(0.15), 250),
          ),
          Positioned(
            top: 200,
            left: -100,
            child: _blob(AppTheme.accent.withOpacity(0.1), 200),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    _buildHeader(),
                    const SizedBox(height: 48),
                    
                    if (!_isLogin) ...[
                      _buildTextField(
                        controller: _nameController,
                        label: 'FULL NAME',
                        icon: Icons.person_outline,
                        hint: 'Sanskar Gupta',
                      ),
                      const SizedBox(height: 20),
                      _buildTextField(
                        controller: _ageController,
                        label: 'AGE',
                        icon: Icons.cake,
                        hint: '20',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 20),
                    ],
                    
                    _buildTextField(
                      controller: _emailController,
                      label: 'EMAIL ADDRESS',
                      icon: Icons.alternate_email,
                      hint: 'user@electrolens.ai',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 20),
                    
                    _buildTextField(
                      controller: _passwordController,
                      label: 'PASSWORD',
                      icon: Icons.lock_outline,
                      hint: '••••••••',
                      isPassword: true,
                    ),
                    
                    const SizedBox(height: 40),
                    _buildActionButton(),
                    const SizedBox(height: 24),
                    _buildToggleLink(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.cyan.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.bolt, color: AppTheme.cyan, size: 32),
        ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
        const SizedBox(height: 24),
        Text(
          _isLogin ? 'Welcome Back,' : 'New Account,',
          style: Theme.of(context).textTheme.displayLarge,
        ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2, end: 0),
        const SizedBox(height: 8),
        Text(
          _isLogin 
            ? 'Sign in to access your neural component database.' 
            : 'Join the community of makers and electronic masters.',
          style: Theme.of(context).textTheme.bodyLarge,
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
            color: Colors.white38,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppTheme.cyan.withOpacity(0.5), size: 20),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return 'This field is required';
            if (!isPassword && label.contains('EMAIL') && !value.contains('@')) return 'Enter a valid email';
            if (!isPassword && label.contains('AGE')) {
              if (int.tryParse(value) == null) return 'Enter a valid age';
            }
            if (isPassword && value.length < 6) return 'Password too short';
            return null;
          },
        ),
      ],
    ).animate().fadeIn(delay: 600.ms).moveY(begin: 20, end: 0);
  }

  Widget _buildActionButton() {
    final auth = Provider.of<AuthService>(context);
    
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.cyan.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: auth.isLoading ? null : _handleSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
        child: auth.isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
            )
          : Text(
              _isLogin ? 'INITIALIZE LINK' : 'CREATE PROTOCOL',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
      ),
    ).animate().fadeIn(delay: 800.ms).scale(duration: 400.ms, curve: Curves.easeOut);
  }

  Widget _buildToggleLink() {
    return Center(
      child: TextButton(
        onPressed: () => setState(() => _isLogin = !_isLogin),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(color: Colors.white54, fontSize: 13),
            children: [
              TextSpan(text: _isLogin ? "Don't have an account? " : "Already have a vault? "),
              TextSpan(
                text: _isLogin ? "REGISTER" : "LOGIN",
                style: const TextStyle(color: AppTheme.cyan, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 1.seconds);
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = Provider.of<AuthService>(context, listen: false);
    bool success;

    if (_isLogin) {
      success = await auth.login(_emailController.text, _passwordController.text);
    } else {
      int age = int.tryParse(_ageController.text) ?? 0;
      success = await auth.register(_nameController.text, _emailController.text, _passwordController.text, age);
    }

    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Authentication Failed. Check signals."),
          backgroundColor: Colors.redAccent,
        ),
      );
    } else if (success && !_isLogin && mounted) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registration Successful! Please login to continue."),
          backgroundColor: AppTheme.cyan,
        ),
      );
      
      setState(() {
        _isLogin = true;
      });
      
      _passwordController.clear();
    }
  }

  Widget _blob(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    ).animate(onPlay: (c) => c.repeat()).scale(
      begin: const Offset(1, 1),
      end: const Offset(1.2, 1.2),
      duration: 5.seconds,
      curve: Curves.easeInOut,
    ).then().scale(
      begin: const Offset(1.2, 1.2),
      end: const Offset(1, 1),
    );
  }
}

