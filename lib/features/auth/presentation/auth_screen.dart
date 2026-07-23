import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../services/firebase/auth_repository.dart';
import '../../../services/local/hive_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final AuthRepository _authRepo = AuthRepository();
  final LocalStorageService _localStore = LocalStorageService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isSignUp = false;
  bool _isLoading = false;

  Future<void> _submitEmailAuth() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in email and password.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isSignUp) {
        await _authRepo.registerWithEmail(email, password);
      } else {
        await _authRepo.signInWithEmail(email, password);
      }
      await _localStore.setGuestMode(false);
      if (mounted) {
        final isOnboarded = await _localStore.isOnboarded();
        context.go(isOnboarded ? '/home' : '/onboarding');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() => _isLoading = true);
    try {
      await _authRepo.signInWithGoogle();
      if ((_authRepo.currentUser != null) && mounted) {
        await _localStore.setGuestMode(false);
        final isOnboarded = await _localStore.isOnboarded();
        context.go(isOnboarded ? '/home' : '/onboarding');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _skipAsGuest() async {
    await _localStore.setGuestMode(true);
    if (mounted) {
      final isOnboarded = await _localStore.isOnboarded();
      context.go(isOnboarded ? '/home' : '/onboarding');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              const Center(
                child: Icon(LucideIcons.camera, size: 56, color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text('NutriLens Account', style: AppTypography.display(textPrimary)),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  _isSignUp ? 'Create your account to sync meal logs' : 'Sign in to access your nutrition diary',
                  style: AppTypography.body(textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(LucideIcons.mail),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(LucideIcons.lock),
                ),
              ),
              const SizedBox(height: 24),

              CustomButton(
                text: _isSignUp ? 'Create Account' : 'Sign In',
                isLoading: _isLoading,
                onPressed: _submitEmailAuth,
              ),
              const SizedBox(height: 16),

              CustomButton(
                text: 'Continue with Google',
                icon: LucideIcons.globe,
                variant: ButtonVariant.outline,
                onPressed: _googleSignIn,
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_isSignUp ? 'Already have an account?' : "Don't have an account?"),
                  TextButton(
                    onPressed: () => setState(() => _isSignUp = !_isSignUp),
                    child: Text(_isSignUp ? 'Sign In' : 'Sign Up'),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Center(
                child: TextButton(
                  onPressed: _skipAsGuest,
                  child: Text('Skip for now (Guest Mode)', style: AppTypography.label(textSecondary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
