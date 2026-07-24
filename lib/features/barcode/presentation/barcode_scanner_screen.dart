import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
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
  bool _isLoading = false;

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
              label: 'Search USDA',
              onPressed: () => context.pushReplacement('/search'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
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

              // Scanner Frame Graphic Container with Glow
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surface1,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.emerald, width: 2),
                  boxShadow: AppColors.shadowGlow,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(LucideIcons.scanLine, size: 64, color: AppColors.emerald)
                            .animate(onPlay: (c) => c.repeat(reverse: true))
                            .scale(begin: const Offset(1, 1), end: const Offset(1.08, 1.08), duration: 1000.ms),
                        const SizedBox(height: 12),
                        Text(
                          'Position barcode within frame',
                          style: AppTypography.body(AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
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
