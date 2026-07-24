import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/custom_button.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isInitializing = true;
  bool _hasPermission = true;
  bool _isFlashOn = false;
  final int _selectedCameraIndex = 0;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        await _setupController(_cameras[_selectedCameraIndex]);
      } else {
        setState(() {
          _isInitializing = false;
          _hasPermission = false;
        });
      }
    } catch (_) {
      setState(() {
        _isInitializing = false;
        _hasPermission = false;
      });
    }
  }

  Future<void> _setupController(CameraDescription description) async {
    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await controller.initialize();
      if (mounted) {
        setState(() {
          _cameraController = controller;
          _isInitializing = false;
          _hasPermission = true;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isInitializing = false;
          _hasPermission = false;
        });
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    try {
      final XFile photo = await _cameraController!.takePicture();
      if (mounted) {
        context.push('/analyzing', extra: File(photo.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to capture photo: $e')),
        );
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        context.push('/analyzing', extra: File(image.path));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gallery selection error: $e')),
        );
      }
    }
  }

  void _toggleFlash() async {
    if (_cameraController == null) return;
    _isFlashOn = !_isFlashOn;
    await _cameraController!.setFlashMode(_isFlashOn ? FlashMode.torch : FlashMode.off);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Full-bleed Camera Preview
            if (_hasPermission && _cameraController != null && _cameraController!.value.isInitialized)
              Positioned.fill(
                child: CameraPreview(_cameraController!),
              )
            else if (_isInitializing)
              const Center(
                child: CircularProgressIndicator(color: AppColors.emerald),
              )
            else
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.cameraOff, size: 64, color: AppColors.error),
                      const SizedBox(height: 16),
                      Text(
                        'Camera Unavailable',
                        style: AppTypography.h2(Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please allow camera permission in settings or choose a photo from your gallery.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body(AppColors.textSecondary),
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        text: 'Choose from Gallery',
                        icon: LucideIcons.image,
                        onPressed: _pickFromGallery,
                      ),
                    ],
                  ),
                ),
              ),

            // Focus Frame Overlay with Animated Emerald Brackets (§6.3)
            if (_hasPermission && _cameraController != null && _cameraController!.value.isInitialized)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.emerald.withValues(alpha: 0.8), width: 2),
                        boxShadow: AppColors.shadowGlow,
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 3,
                              color: AppColors.emeraldBright,
                            )
                                .animate(onPlay: (c) => c.repeat(reverse: true))
                                .slideY(begin: 0, end: 90, duration: 1500.ms),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Frosted Pill Helper Text
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(LucideIcons.scan, color: AppColors.emerald, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'Center your food in the frame',
                            style: AppTypography.label(Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Top Control Bar
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.x, color: Colors.white, size: 22),
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _toggleFlash,
                        icon: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isFlashOn ? LucideIcons.zap : LucideIcons.zapOff,
                            color: _isFlashOn ? AppColors.emerald : Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => context.push('/barcode'),
                        icon: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(LucideIcons.qrCode, color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Bottom Shutter & Gallery Controls
            Positioned(
              bottom: 36,
              left: 24,
              right: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: _pickFromGallery,
                    icon: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.image, color: Colors.white, size: 26),
                    ),
                  ),

                  // Main Shutter Button with Glow
                  GestureDetector(
                    onTap: _capturePhoto,
                    child: Container(
                      height: 80,
                      width: 80,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.emerald, width: 4),
                        boxShadow: AppColors.shadowGlow,
                      ),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppColors.emerald,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(LucideIcons.camera, color: AppColors.textOnEmerald, size: 36),
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () => context.push('/search'),
                    icon: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.search, color: Colors.white, size: 26),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
