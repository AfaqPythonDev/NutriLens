import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'firebase_options.dart';
import 'screens/admin_dashboard_shell.dart';
import 'screens/admin_login_screen.dart';
import 'services/admin_auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const NutriLensAdminWebApp());
}

class NutriLensAdminWebApp extends StatefulWidget {
  const NutriLensAdminWebApp({super.key});

  @override
  State<NutriLensAdminWebApp> createState() => _NutriLensAdminWebAppState();
}

class _NutriLensAdminWebAppState extends State<NutriLensAdminWebApp> {
  final AdminAuthService _authService = AdminAuthService();
  bool _isCheckingRole = true;
  bool _isAdminAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkCurrentAuth();
  }

  Future<void> _checkCurrentAuth() async {
    final user = _authService.currentUser;
    if (user != null) {
      try {
        final role = await _authService.fetchAdminRole(user.uid);
        if (role == 'admin') {
          if (mounted) {
            setState(() {
              _isAdminAuthenticated = true;
              _isCheckingRole = false;
            });
          }
          return;
        }
      } catch (_) {}
    }

    if (mounted) {
      setState(() {
        _isAdminAuthenticated = false;
        _isCheckingRole = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriLens — Admin Web Dashboard',
      debugShowCheckedModeBanner: false,
      theme: AdminTheme.themeData,
      home: _isCheckingRole
          ? const Scaffold(
              backgroundColor: AdminTheme.bgBase,
              body: Center(
                child: CircularProgressIndicator(color: AdminTheme.emerald),
              ),
            )
          : _isAdminAuthenticated
              ? AdminDashboardShell(
                  onSignOut: () {
                    setState(() => _isAdminAuthenticated = false);
                  },
                )
              : AdminLoginScreen(
                  onLoginSuccess: () {
                    setState(() => _isAdminAuthenticated = true);
                  },
                ),
    );
  }
}

extension on AdminAuthService {
  Future<String> fetchAdminRole(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final disabled = doc.data()?['disabled'] as bool? ?? false;
        if (disabled) return 'user';
        return doc.data()?['role'] as String? ?? 'user';
      }
    } catch (_) {}
    return 'user';
  }
}
