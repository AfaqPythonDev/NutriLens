import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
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
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Reset Password'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Enter your registered email address below to receive password reset instructions.'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: resetEmailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(LucideIcons.mail),
                    ),
                  ),
                  if (resetError != null) ...[
                    const SizedBox(height: 12),
                    Text(resetError!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                  ],
                  if (successMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(successMessage!, style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold)),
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
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.black,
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
    if (mounted) {
      final isOnboarded = await _localStore.isOnboarded();
      context.go(isOnboarded ? '/home' : '/onboarding');
    }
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
              const SizedBox(height: 24),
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
                  _isSignUp
                      ? 'Create your account to sync meal logs across devices'
                      : 'Sign in to access your cloud nutrition diary & goal tracker',
                  style: AppTypography.body(textSecondary),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 28),

              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.alertCircle, color: AppColors.error, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: AppTypography.caption(AppColors.error).copyWith(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              if (_isSignUp) ...[
                TextField(
                  controller: _fullNameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(LucideIcons.user),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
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
              const SizedBox(height: 16),

              if (_isSignUp) ...[
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm Password',
                    prefixIcon: Icon(LucideIcons.shieldCheck),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (!_isSignUp) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _showForgotPasswordDialog,
                    child: const Text('Forgot Password?'),
                  ),
                ),
              ],
              const SizedBox(height: 16),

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
                onPressed: _isLoading ? null : _googleSignIn,
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_isSignUp ? 'Already have an account?' : "Don't have an account?"),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isSignUp = !_isSignUp;
                        _errorMessage = null;
                      });
                    },
                    child: Text(_isSignUp ? 'Sign In' : 'Sign Up'),
                  ),
                ],
              ),

              const SizedBox(height: 12),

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
