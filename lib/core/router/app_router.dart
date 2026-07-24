import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../admin_main.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/typography.dart';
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

CustomTransitionPage<void> _buildFadeThroughPage({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      );
    },
  );
}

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
          return null;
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
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) {
            return MainShellScaffold(child: child);
          },
          routes: [
            GoRoute(
              path: '/home',
              pageBuilder: (context, state) => _buildFadeThroughPage(
                context: context,
                state: state,
                child: const DashboardScreen(),
              ),
            ),
            GoRoute(
              path: '/history',
              pageBuilder: (context, state) => _buildFadeThroughPage(
                context: context,
                state: state,
                child: const HistoryScreen(),
              ),
            ),
          ],
        ),

        GoRoute(
          path: '/onboarding',
          pageBuilder: (context, state) => _buildFadeThroughPage(
            context: context,
            state: state,
            child: const OnboardingScreen(),
          ),
        ),
        GoRoute(
          path: '/auth',
          pageBuilder: (context, state) => _buildFadeThroughPage(
            context: context,
            state: state,
            child: const AuthScreen(),
          ),
        ),
        GoRoute(
          path: '/profile',
          pageBuilder: (context, state) => _buildFadeThroughPage(
            context: context,
            state: state,
            child: const ProfileScreen(),
          ),
        ),
        GoRoute(
          path: '/scan',
          pageBuilder: (context, state) => _buildFadeThroughPage(
            context: context,
            state: state,
            child: const CameraScreen(),
          ),
        ),
        GoRoute(
          path: '/analyzing',
          pageBuilder: (context, state) {
            final file = state.extra as File;
            return _buildFadeThroughPage(
              context: context,
              state: state,
              child: AnalyzingScreen(imageFile: file),
            );
          },
        ),
        GoRoute(
          path: '/result',
          pageBuilder: (context, state) {
            final result = state.extra as FoodResult;
            return _buildFadeThroughPage(
              context: context,
              state: state,
              child: ResultScreen(foodResult: result),
            );
          },
        ),
        GoRoute(
          path: '/rejected',
          pageBuilder: (context, state) {
            final reason = state.extra as String? ?? "This image doesn't look like food.";
            return _buildFadeThroughPage(
              context: context,
              state: state,
              child: RejectedScreen(reason: reason),
            );
          },
        ),
        GoRoute(
          path: '/barcode',
          pageBuilder: (context, state) => _buildFadeThroughPage(
            context: context,
            state: state,
            child: const BarcodeScannerScreen(),
          ),
        ),
        GoRoute(
          path: '/search',
          pageBuilder: (context, state) => _buildFadeThroughPage(
            context: context,
            state: state,
            child: const ManualSearchScreen(),
          ),
        ),
        GoRoute(
          path: '/admin',
          pageBuilder: (context, state) => _buildFadeThroughPage(
            context: context,
            state: state,
            child: const AdminRootView(),
          ),
        ),
      ],
    );
  }
}

/// Navigation Shell Scaffold with Bottom Nav & Center Scan FAB (§6.2)
class MainShellScaffold extends StatelessWidget {
  final Widget child;

  const MainShellScaffold({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/history')) return 2;
    return 0; // /home
  }

  void _onItemTapped(int index, BuildContext context) {
    HapticFeedback.lightImpact();
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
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
      floatingActionButton: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: AppColors.shadowGlow,
        ),
        child: FloatingActionButton(
          onPressed: () {
            HapticFeedback.mediumImpact();
            context.push('/scan');
          },
          backgroundColor: AppColors.emerald,
          elevation: 6,
          shape: const CircleBorder(),
          child: const Icon(LucideIcons.camera, color: AppColors.textOnEmerald, size: 28),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: AppColors.surface1,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Dashboard Tab
              GestureDetector(
                onTap: () => _onItemTapped(0, context),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.layoutDashboard,
                      color: selectedIndex == 0 ? AppColors.emerald : AppColors.textTertiary,
                      size: 22,
                    ),
                    const SizedBox(height: 4),
                    if (selectedIndex == 0)
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          color: AppColors.emerald,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      Text(
                        'Dashboard',
                        style: AppTypography.micro(AppColors.textTertiary).copyWith(fontSize: 10),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 48), // Center FAB notched overhang gap

              // History Tab
              GestureDetector(
                onTap: () => _onItemTapped(2, context),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.history,
                      color: selectedIndex == 2 ? AppColors.emerald : AppColors.textTertiary,
                      size: 22,
                    ),
                    const SizedBox(height: 4),
                    if (selectedIndex == 2)
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          color: AppColors.emerald,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      Text(
                        'History',
                        style: AppTypography.micro(AppColors.textTertiary).copyWith(fontSize: 10),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
