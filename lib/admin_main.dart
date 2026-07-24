import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/presentation/admin_dashboard_screen.dart';
import 'features/admin/presentation/admin_login_screen.dart';
import 'firebase_options.dart';
import 'services/firebase/auth_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {}
  runApp(const ProviderScope(child: AdminWebApp()));
}

class AdminWebApp extends StatelessWidget {
  const AdminWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriLens Admin Control Panel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AdminRootView(),
    );
  }
}

class AdminRootView extends StatefulWidget {
  const AdminRootView({super.key});

  @override
  State<AdminRootView> createState() => _AdminRootViewState();
}

class _AdminRootViewState extends State<AdminRootView> {
  final AuthRepository _authRepo = AuthRepository();
  bool _isAdminAuthenticated = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkInitialAdminState();
  }

  Future<void> _checkInitialAdminState() async {
    final user = _authRepo.currentUser;
    if (user != null) {
      final role = await _authRepo.fetchUserRole(user.uid);
      if (role == 'admin') {
        if (mounted) {
          setState(() {
            _isAdminAuthenticated = true;
            _isChecking = false;
          });
        }
        return;
      }
    }

    if (mounted) {
      setState(() {
        _isAdminAuthenticated = false;
        _isChecking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF10B981)),
        ),
      );
    }

    if (_isAdminAuthenticated) {
      return AdminDashboardScreen(
        onSignOut: () {
          setState(() => _isAdminAuthenticated = false);
        },
      );
    }

    return AdminLoginScreen(
      onAdminAuthenticated: () {
        setState(() => _isAdminAuthenticated = true);
      },
    );
  }
}
