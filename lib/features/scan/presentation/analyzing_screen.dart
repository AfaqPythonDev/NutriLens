import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/config/env.dart';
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
  String _statusText = 'Compressing image...';

  @override
  void initState() {
    super.initState();
    _startAnalysis();
  }

  Future<void> _startAnalysis() async {
    try {
      if (_isCanceled) return;

      setState(() => _statusText = 'Compressing image...');
      final compressedFile = await ImageCompressor.compressImage(widget.imageFile);

      if (_isCanceled) return;
      setState(() => _statusText = 'Analyzing meal with Gemini AI...');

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

      final isMissingKey = e.toString().contains('MISSING_API_KEY') || e.toString().contains('Gemini API key');

      if (isMissingKey) {
        _showApiKeyDialog();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 10),
          content: Text(
            isMissingKey
                ? 'Gemini API key is not configured. Please enter your API key.'
                : 'Analysis error: ${e.toString()}',
          ),
          action: SnackBarAction(
            label: isMissingKey ? 'Set API Key' : 'Retry',
            onPressed: () {
              if (isMissingKey) {
                _showApiKeyDialog();
              } else {
                _startAnalysis();
              }
            },
          ),
        ),
      );
    }
  }

  void _showApiKeyDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(LucideIcons.key, color: AppColors.primary),
            const SizedBox(width: 10),
            Text('Gemini API Key Required', style: AppTypography.h3(AppColors.darkTextPrimary)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NutriLens uses Google Gemini AI to analyze meal photos and extract nutrition data.',
              style: AppTypography.body(AppColors.darkTextSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              style: AppTypography.body(AppColors.darkTextPrimary),
              decoration: InputDecoration(
                hintText: 'Paste API Key (e.g. AIzaSy...)',
                labelText: 'Gemini API Key',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Need a key? Get a free key at aistudio.google.com',
              style: AppTypography.caption(AppColors.primary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _cancel();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final key = controller.text.trim();
              if (key.isNotEmpty) {
                await Env.setGeminiApiKey(key);
                if (mounted) {
                  Navigator.pop(ctx);
                  _startAnalysis();
                }
              }
            },
            child: const Text('Save & Analyze', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _cancel() {
    _isCanceled = true;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Analyzing Meal', style: AppTypography.h1(textPrimary)),
                  IconButton(
                    onPressed: _cancel,
                    icon: const Icon(LucideIcons.x),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Preview Image Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.file(
                  widget.imageFile,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 32),

              // Shimmer Cards Skeleton Preview
              const ShimmerSkeleton(width: double.infinity, height: 28, borderRadius: 8),
              const SizedBox(height: 12),
              const ShimmerSkeleton(width: 180, height: 20, borderRadius: 6),
              const SizedBox(height: 32),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: const [
                  ShimmerSkeleton(width: 80, height: 60, borderRadius: 12),
                  ShimmerSkeleton(width: 80, height: 60, borderRadius: 12),
                  ShimmerSkeleton(width: 80, height: 60, borderRadius: 12),
                ],
              ),

              const Spacer(),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _statusText,
                    style: AppTypography.body(AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              CustomButton(
                text: 'Cancel',
                variant: ButtonVariant.outline,
                onPressed: _cancel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
