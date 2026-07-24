import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../services/nutrition/open_food_facts_service.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final OpenFoodFactsService _offService = OpenFoodFactsService();
  final TextEditingController _barcodeController = TextEditingController();
  final BarcodeScanner _barcodeScanner = BarcodeScanner();

  CameraController? _cameraController;
  bool _isInitializingCamera = true;
  bool _hasCameraPermission = true;
  bool _isLoading = false;
  bool _isScanning = false;
  Timer? _autoScanTimer;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        final backCamera = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        );
        final controller = CameraController(
          backCamera,
          ResolutionPreset.medium,
          enableAudio: false,
        );
        await controller.initialize();
        if (mounted) {
          setState(() {
            _cameraController = controller;
            _isInitializingCamera = false;
            _hasCameraPermission = true;
          });
          _startAutoScan();
        }
      } else {
        if (mounted) {
          setState(() {
            _isInitializingCamera = false;
            _hasCameraPermission = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isInitializingCamera = false;
          _hasCameraPermission = false;
        });
      }
    }
  }

  void _startAutoScan() {
    _autoScanTimer?.cancel();
    _autoScanTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      _scanFrame();
    });
  }

  Future<void> _scanFrame() async {
    if (_isScanning || _isLoading || _cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    _isScanning = true;

    try {
      final XFile photo = await _cameraController!.takePicture();
      final inputImage = InputImage.fromFilePath(photo.path);
      final barcodes = await _barcodeScanner.processImage(inputImage);

      try {
        File(photo.path).delete();
      } catch (_) {}

      if (barcodes.isNotEmpty) {
        final code = barcodes.first.rawValue ?? barcodes.first.displayValue;
        if (code != null && code.trim().isNotEmpty) {
          _autoScanTimer?.cancel();
          _barcodeController.text = code;
          await _processBarcode(code);
          return;
        }
      }
    } catch (_) {
    } finally {
      _isScanning = false;
    }
  }

  Future<void> _processBarcode(String barcode) async {
    if (barcode.trim().isEmpty) return;
    setState(() => _isLoading = true);

    try {
      final foodResult = await _offService.getProductByBarcode(barcode.trim());
      if (mounted) {
        context.pushReplacement('/result', extra: foodResult);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            action: SnackBarAction(
              label: 'Search Database',
              onPressed: () => context.pushReplacement('/search'),
            ),
          ),
        );
        _startAutoScan();
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _autoScanTimer?.cancel();
    _barcodeScanner.close();
    _cameraController?.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        title: const Text('Barcode Scanner'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(left: 24, right: 24, top: 20, bottom: 90),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Live Camera Scanner Frame Container with Glow
              Container(
                height: 240,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface1,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.emerald, width: 2),
                  boxShadow: AppColors.shadowGlow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_hasCameraPermission && _cameraController != null && _cameraController!.value.isInitialized)
                        SizedBox.expand(
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: _cameraController!.value.previewSize!.height,
                              height: _cameraController!.value.previewSize!.width,
                              child: CameraPreview(_cameraController!),
                            ),
                          ),
                        )
                      else if (_isInitializingCamera)
                        const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: AppColors.emerald),
                            SizedBox(height: 12),
                            Text('Starting camera...', style: TextStyle(color: AppColors.textSecondary)),
                          ],
                        )
                      else
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(LucideIcons.cameraOff, size: 48, color: AppColors.error),
                            const SizedBox(height: 8),
                            Text(
                              'Camera Unavailable',
                              style: AppTypography.h3(AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Enter barcode manually below',
                              style: AppTypography.caption(AppColors.textSecondary),
                            ),
                          ],
                        ),

                      // Animated Laser Scanner Bar & Indicator
                      if (_hasCameraPermission && _cameraController != null && _cameraController!.value.isInitialized) ...[
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              color: AppColors.emeraldBright,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.emeraldBright.withValues(alpha: 0.8),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .slideY(begin: 0, end: 75, duration: 1800.ms),
                        ),
                        Positioned(
                          bottom: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.scanLine, size: 16, color: AppColors.emerald),
                                SizedBox(width: 8),
                                Text(
                                  'Scanning automatically...',
                                  style: TextStyle(color: Colors.white, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              Text(
                'Enter Barcode (EAN / UPC)',
                style: AppTypography.h2(AppColors.textPrimary),
              ),
              const SizedBox(height: 16),

              AppTextField(
                controller: _barcodeController,
                labelText: 'e.g. 737628064502',
                prefixIcon: LucideIcons.scanLine,
                keyboardType: TextInputType.number,
                suffixIcon: IconButton(
                  icon: const Icon(LucideIcons.arrowRight, color: AppColors.emerald),
                  onPressed: () => _processBarcode(_barcodeController.text),
                ),
              ),
              const SizedBox(height: 20),

              PrimaryButton(
                text: 'Lookup Product',
                icon: LucideIcons.search,
                isLoading: _isLoading,
                onPressed: () => _processBarcode(_barcodeController.text),
              ),

              const SizedBox(height: 32),

              GhostButton(
                text: "Can't scan barcode? Search database",
                onPressed: () => context.pushReplacement('/search'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
