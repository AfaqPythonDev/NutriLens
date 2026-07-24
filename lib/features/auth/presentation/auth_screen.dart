import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../services/firebase/auth_repository.dart';
import '../../../services/firebase/firestore_repository.dart';
import '../../../services/local/hive_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final AuthRepository _authRepo = AuthRepository();
  final FirestoreRepository _firestoreRepo = FirestoreRepository();
  final LocalStorageService _localStore = LocalStorageService();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isSignUp = false;
  bool _isLoading = false;
  String? _errorMessage;

  Future<void> _submitEmailAuth() async {
    setState(() => _errorMessage = null);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final fullName = _fullNameController.text.trim();
    final confirmPassword = _confirmPasswordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Please fill in all required fields.');
      return;
    }

    if (_isSignUp) {
      if (fullName.isEmpty) {
        setState(() => _errorMessage = 'Please enter your full name.');
        return;
      }
      if (password != confirmPassword) {
        setState(() => _errorMessage = 'Passwords do not match.');
        return;
      }
      if (password.length < 6) {
        setState(() => _errorMessage = 'Password must be at least 6 characters.');
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      if (_isSignUp) {
        await _authRepo.registerWithEmail(
          email: email,
          password: password,
          fullName: fullName,
        );
      } else {
        await _authRepo.signInWithEmail(email, password);
      }

      await _localStore.setGuestMode(false);

      final user = _authRepo.currentUser;
      if (user != null) {
        await _firestoreRepo.migrateGuestDataToUser(user.uid);
      }

      if (mounted) {
        final isOnboarded = await _localStore.isOnboarded();
        if (!mounted) return;
        context.go(isOnboarded ? '/home' : '/onboarding');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString().replaceAll('AuthFailure: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userCredential = await _authRepo.signInWithGoogle();
      final user = userCredential?.user ?? _authRepo.currentUser;

      if (user != null && mounted) {
        await _localStore.setGuestMode(false);
        await _firestoreRepo.migrateGuestDataToUser(user.uid);
        final isOnboarded = await _localStore.isOnboarded();
        if (!mounted) return;
        context.go(isOnboarded ? '/home' : '/onboarding');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString().replaceAll('AuthFailure: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailController = TextEditingController(text: _emailController.text);
    showDialog(
      context: context,
      builder: (ctx) {
        bool isSending = false;
        String? resetError;
        String? successMessage;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface1,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text('Reset Password', style: AppTypography.h2(AppColors.textPrimary)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Enter your registered email address below to receive password reset instructions.',
                    style: AppTypography.caption(AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: resetEmailController,
                    labelText: 'Email Address',
                    prefixIcon: LucideIcons.mail,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  if (resetError != null) ...[
                    const SizedBox(height: 12),
                    Text(resetError!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                  ],
                  if (successMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(successMessage!, style: const TextStyle(color: AppColors.emerald, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald,
                    foregroundColor: AppColors.textOnEmerald,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: isSending
                      ? null
                      : () async {
                          final email = resetEmailController.text.trim();
                          if (email.isEmpty) {
                            setDialogState(() => resetError = 'Please enter your email.');
                            return;
                          }
                          setDialogState(() {
                            isSending = true;
                            resetError = null;
                          });
                          try {
                            await _authRepo.sendPasswordResetEmail(email);
                            setDialogState(() {
                              isSending = false;
                              successMessage = 'Password reset email sent! Please check your inbox.';
                            });
                          } catch (e) {
                            setDialogState(() {
                              isSending = false;
                              resetError = e.toString().replaceAll('AuthFailure: ', '');
                            });
                          }
                        },
                  child: isSending
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Send Reset Link'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _skipAsGuest() async {
    await _localStore.setGuestMode(true);
    if (!mounted) return;
    final isOnboarded = await _localStore.isOnboarded();
    if (!mounted) return;
    context.go(isOnboarded ? '/home' : '/onboarding');
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              // Logo mark at top (§6.10)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: AppColors.emeraldTint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(LucideIcons.camera, size: 52, color: AppColors.emerald),
                ).animate().scale(duration: 300.ms, curve: Curves.easeOutBack),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text('NutriLens Account', style: AppTypography.h1(AppColors.textPrimary)),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  _isSignUp
                      ? 'Create your account to sync meal logs across devices'
                      : 'Sign in to access your cloud nutrition diary & goal tracker',
                  style: AppTypography.body(AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 28),

              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.alertCircle, color: AppColors.error, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: AppTypography.caption(AppColors.error),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              if (_isSignUp) ...[
                AppTextField(
                  controller: _fullNameController,
                  labelText: 'Full Name',
                  prefixIcon: LucideIcons.user,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),
              ],

              AppTextField(
                controller: _emailController,
                labelText: 'Email Address',
                prefixIcon: LucideIcons.mail,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _passwordController,
                labelText: 'Password',
                prefixIcon: LucideIcons.lock,
                obscureText: true,
              ),
              const SizedBox(height: 16),

              if (_isSignUp) ...[
                AppTextField(
                  controller: _confirmPasswordController,
                  labelText: 'Confirm Password',
                  prefixIcon: LucideIcons.shieldCheck,
                  obscureText: true,
                ),
                const SizedBox(height: 16),
              ],

              if (!_isSignUp) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _showForgotPasswordDialog,
                    child: Text('Forgot Password?', style: AppTypography.label(AppColors.emerald)),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              PrimaryButton(
                text: _isSignUp ? 'Create Account' : 'Sign In',
                isLoading: _isLoading,
                showGlow: true,
                onPressed: _submitEmailAuth,
              ),
              const SizedBox(height: 16),

              SecondaryButton(
                text: 'Continue with Google',
                icon: LucideIcons.globe,
                onPressed: _isLoading ? null : _googleSignIn,
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isSignUp ? 'Already have an account?' : "Don't have an account?",
                    style: AppTypography.body(AppColors.textSecondary),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isSignUp = !_isSignUp;
                        _errorMessage = null;
                      });
                    },
                    child: Text(_isSignUp ? 'Sign In' : 'Sign Up', style: AppTypography.bodyBold(AppColors.emerald)),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Center(
                child: GhostButton(
                  text: 'Skip for now (Guest Mode)',
                  onPressed: _skipAsGuest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
