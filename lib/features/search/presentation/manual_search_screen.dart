import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/shimmer_loader.dart';
import '../../../models/food_result.dart';
import '../../../services/nutrition/usda_service.dart';

class ManualSearchScreen extends StatefulWidget {
  const ManualSearchScreen({super.key});

  @override
  State<ManualSearchScreen> createState() => _ManualSearchScreenState();
}

class _ManualSearchScreenState extends State<ManualSearchScreen> {
  final UsdaService _usdaService = UsdaService();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounceTimer;

  List<FoodResult> _searchResults = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  void _onSearchChanged(String query) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) {
      setState(() {
        _searchResults = [];
        _hasSearched = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final results = await _usdaService.searchFood(cleanQuery);
      if (mounted) {
        setState(() => _searchResults = results);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        title: const Text('Search Food Database'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: AppTextField(
                controller: _searchController,
                labelText: 'Search food (e.g. Chicken Breast, Rice)',
                prefixIcon: LucideIcons.search,
                onChanged: _onSearchChanged,
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(LucideIcons.x, color: AppColors.textTertiary),
                        onPressed: () {
                          _searchController.clear();
                          _performSearch('');
                        },
                      )
                    : null,
              ),
            ),

            Expanded(
              child: _isLoading
                  ? ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: 6,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, __) => const SkeletonLoader(width: double.infinity, height: 72, borderRadius: 20),
                    )
                  : _searchResults.isNotEmpty
                      ? ListView.builder(
                          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 90),
                          itemCount: _searchResults.length,
                          itemBuilder: (context, index) {
                            final food = _searchResults[index];
                            return AppCard(
                              margin: const EdgeInsets.only(bottom: 12),
                              onTap: () => context.push('/result', extra: food),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.emeraldTint,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(LucideIcons.utensils, color: AppColors.emerald, size: 22),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          food.name,
                                          style: AppTypography.bodyBold(AppColors.textPrimary),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${food.category} • ${food.nutrition.calories.toInt()} kcal per 100g',
                                          style: AppTypography.caption(AppColors.textSecondary),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'P: ${food.nutrition.protein.toInt()}g • C: ${food.nutrition.carbs.toInt()}g • F: ${food.nutrition.fat.toInt()}g',
                                          style: AppTypography.micro(AppColors.textTertiary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(LucideIcons.chevronRight, size: 20, color: AppColors.textTertiary),
                                ],
                              ),
                            ).animate().fadeIn(duration: 200.ms, delay: (index * 30).ms);
                          },
                        )
                      : _hasSearched
                          ? const EmptyStateWidget(
                              icon: LucideIcons.searchX,
                              title: 'No foods found',
                              description: 'Try searching with a different item name or brand.',
                            )
                          : const EmptyStateWidget(
                              icon: LucideIcons.search,
                              title: 'USDA Food Search',
                              description: 'Type any food or ingredient above to look up verified nutrition data.',
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
