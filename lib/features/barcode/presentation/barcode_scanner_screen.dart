import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Barcode Scanner'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Target Frame Graphic Container
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(LucideIcons.scanLine, size: 64, color: AppColors.primary),
                    const SizedBox(height: 12),
                    Text(
                      'Position barcode within frame',
                      style: AppTypography.body(textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Manual Barcode Code Entry Input
              Text(
                'Enter Barcode (EAN / UPC)',
                style: AppTypography.h2(textPrimary),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _barcodeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'e.g. 737628064502',
                  prefixIcon: const Icon(LucideIcons.scanLine),
                  suffixIcon: IconButton(
                    icon: const Icon(LucideIcons.arrowRight, color: AppColors.primary),
                    onPressed: () => _processBarcode(_barcodeController.text),
                  ),
                ),
                onSubmitted: _processBarcode,
              ),
              const SizedBox(height: 20),

              CustomButton(
                text: 'Lookup Product',
                icon: LucideIcons.search,
                isLoading: _isLoading,
                onPressed: () => _processBarcode(_barcodeController.text),
              ),

              const Spacer(),

              TextButton(
                onPressed: () => context.pushReplacement('/search'),
                child: Text(
                  "Can't scan barcode? Search database",
                  style: AppTypography.label(textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
