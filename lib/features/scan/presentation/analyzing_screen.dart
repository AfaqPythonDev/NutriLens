import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/shimmer_loader.dart';
import '../data/gemini_service.dart';
import '../data/image_compressor.dart';

class AnalyzingScreen extends StatefulWidget {
  final File imageFile;

  const AnalyzingScreen({super.key, required this.imageFile});

  @override
  State<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends State<AnalyzingScreen> {
  final GeminiService _geminiService = GeminiService();
  bool _isCanceled = false;
  int _statusIndex = 0;
  Timer? _statusTimer;

  final List<String> _statusLines = [
    'Detecting food in photo…',
    'Identifying dish & ingredients…',
    'Estimating nutritional macros…',
  ];

  @override
  void initState() {
    super.initState();
    _startStatusTimer();
    _startAnalysis();
  }

  void _startStatusTimer() {
    _statusTimer = Timer.periodic(const Duration(milliseconds: 1400), (timer) {
      if (mounted && !_isCanceled) {
        setState(() {
          _statusIndex = (_statusIndex + 1) % _statusLines.length;
        });
      }
    });
  }

  Future<void> _startAnalysis() async {
    try {
      if (_isCanceled) return;

      final compressedFile = await ImageCompressor.compressImage(widget.imageFile);

      if (_isCanceled) return;

      final result = await _geminiService.analyzeFoodImage(compressedFile);

      if (_isCanceled || !mounted) return;

      if (!result.isFood) {
        context.pushReplacement(
          '/rejected',
          extra: result.notes ?? "This photo doesn't look like food. Point the camera at a meal or drink.",
        );
      } else {
        context.pushReplacement('/result', extra: result);
      }
    } catch (e) {
      if (_isCanceled || !mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          content: Text('Analysis error: ${e.toString()}'),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: _startAnalysis,
          ),
        ),
      );
    }
  }

  void _cancel() {
    _isCanceled = true;
    _statusTimer?.cancel();
    context.pop();
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Analyzing Meal', style: AppTypography.h1(AppColors.textPrimary)),
                  IconButton(
                    onPressed: _cancel,
                    icon: const Icon(LucideIcons.x, color: AppColors.textPrimary),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Captured photo dimmed in background with scanning line animation (§6.4)
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.file(
                          widget.imageFile,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          height: 3,
                          decoration: const BoxDecoration(
                            color: AppColors.emeraldBright,
                            boxShadow: AppColors.shadowGlow,
                          ),
                        )
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .slideY(begin: 0, end: 70, duration: 1400.ms),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Skeleton Loaders for incoming result card
              const SkeletonLoader(width: double.infinity, height: 28, borderRadius: 10),
              const SizedBox(height: 12),
              const SkeletonLoader(width: 200, height: 20, borderRadius: 8),
              const SizedBox(height: 28),

              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  SkeletonLoader(width: 90, height: 60, borderRadius: 16),
                  SkeletonLoader(width: 90, height: 60, borderRadius: 16),
                  SkeletonLoader(width: 90, height: 60, borderRadius: 16),
                ],
              ),

              const Spacer(),

              // Rotating status indicator line
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.emerald),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      _statusLines[_statusIndex],
                      key: ValueKey<int>(_statusIndex),
                      style: AppTypography.body(AppColors.emerald),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              SecondaryButton(
                text: 'Cancel',
                onPressed: _cancel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
