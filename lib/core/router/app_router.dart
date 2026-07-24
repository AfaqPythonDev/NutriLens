import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../admin_main.dart';
import '../../core/theme/colors.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/barcode/presentation/barcode_scanner_screen.dart';
import '../../features/diary/presentation/dashboard_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/scan/presentation/analyzing_screen.dart';
import '../../features/scan/presentation/camera_screen.dart';
import '../../features/scan/presentation/rejected_screen.dart';
import '../../features/scan/presentation/result_screen.dart';
import '../../features/search/presentation/manual_search_screen.dart';
import '../../models/food_result.dart';

import 'package:firebase_auth/firebase_auth.dart';
import '../../services/local/hive_service.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

class AppRouter {
  AppRouter._();

  static GoRouter createRouter({required String initialLocation}) {
    final localStore = LocalStorageService();

    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: initialLocation,
      redirect: (BuildContext context, GoRouterState state) async {
        final user = FirebaseAuth.instance.currentUser;
        final isGuest = await localStore.isGuestMode();
        final allowedIn = (user != null) || isGuest;
        final isAuthRoute = state.uri.path == '/auth';
        final isAdminRoute = state.uri.path == '/admin';

        if (isAdminRoute) {
          return null; // Admin route manages its own auth and role verification
        }

        if (!allowedIn && !isAuthRoute) {
          return '/auth';
        }

        if (allowedIn && isAuthRoute) {
          final isOnboarded = await localStore.isOnboarded();
          return isOnboarded ? '/home' : '/onboarding';
        }

        return null;
      },
      routes: [
        // Shell route for persistent bottom navigation
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) {
            return MainShellScaffold(child: child);
          },
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/history',
              builder: (context, state) => const HistoryScreen(),
            ),
          ],
        ),

        // Fullscreen Modal & Navigation Routes
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: '/auth',
          builder: (context, state) => const AuthScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
        GoRoute(
          path: '/scan',
          builder: (context, state) => const CameraScreen(),
        ),
        GoRoute(
          path: '/analyzing',
          builder: (context, state) {
            final file = state.extra as File;
            return AnalyzingScreen(imageFile: file);
          },
        ),
        GoRoute(
          path: '/result',
          builder: (context, state) {
            final result = state.extra as FoodResult;
            return ResultScreen(foodResult: result);
          },
        ),
        GoRoute(
          path: '/rejected',
          builder: (context, state) {
            final reason = state.extra as String? ?? "This image doesn't look like food.";
            return RejectedScreen(reason: reason);
          },
        ),
        GoRoute(
          path: '/barcode',
          builder: (context, state) => const BarcodeScannerScreen(),
        ),
        GoRoute(
          path: '/search',
          builder: (context, state) => const ManualSearchScreen(),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminRootView(),
        ),
      ],
    );
  }
}

/// Navigation Shell Scaffold with Bottom Nav & Center Scan FAB
class MainShellScaffold extends StatelessWidget {
  final Widget child;

  const MainShellScaffold({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/history')) return 2;
    return 0; // /home
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        // Center Scan FAB index
        context.push('/scan');
        break;
      case 2:
        context.go('/history');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: child,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/scan'),
        backgroundColor: AppColors.primary,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(LucideIcons.camera, color: Colors.black, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(
                LucideIcons.layoutDashboard,
                color: selectedIndex == 0 ? AppColors.primary : AppColors.darkTextSecondary,
              ),
              onPressed: () => _onItemTapped(0, context),
            ),
            const SizedBox(width: 48), // Space for center FAB
            IconButton(
              icon: Icon(
                LucideIcons.history,
                color: selectedIndex == 2 ? AppColors.primary : AppColors.darkTextSecondary,
              ),
              onPressed: () => _onItemTapped(2, context),
            ),
          ],
        ),
      ),
    );
  }
}
