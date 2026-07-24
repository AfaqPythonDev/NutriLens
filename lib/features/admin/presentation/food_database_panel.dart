import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/colors.dart';
import '../../../models/food_db_item.dart';
import '../../../services/firebase/firestore_repository.dart';

class FoodDatabasePanel extends StatefulWidget {
  const FoodDatabasePanel({super.key});

  @override
  State<FoodDatabasePanel> createState() => _FoodDatabasePanelState();
}

class _FoodDatabasePanelState extends State<FoodDatabasePanel> {
  final FirestoreRepository _repository = FirestoreRepository();
  List<FoodDbItem> _foods = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchFoods();
  }

  Future<void> _fetchFoods() async {
    setState(() => _isLoading = true);
    final foods = await _repository.getGlobalFoods();
    if (mounted) {
      setState(() {
        _foods = foods;
        _isLoading = false;
      });
    }
  }

  Future<void> _openFoodDialog([FoodDbItem? existing]) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final brandController = TextEditingController(text: existing?.brand ?? '');
    final caloriesController = TextEditingController(text: existing?.calories.toString() ?? '');
    final proteinController = TextEditingController(text: existing?.protein.toString() ?? '');
    final carbsController = TextEditingController(text: existing?.carbs.toString() ?? '');
    final fatController = TextEditingController(text: existing?.fat.toString() ?? '');
    final servingController = TextEditingController(text: existing?.servingSize.toString() ?? '100');
    final barcodeController = TextEditingController(text: existing?.barcode ?? '');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(existing == null ? 'Add Verified Food' : 'Edit Verified Food', style: const TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Food Name', labelStyle: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: brandController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Brand (Optional)', labelStyle: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: caloriesController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Calories (kcal)', labelStyle: TextStyle(color: Colors.white70)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: proteinController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Protein (g)', labelStyle: TextStyle(color: Colors.white70)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: carbsController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Carbs (g)', labelStyle: TextStyle(color: Colors.white70)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: fatController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Fat (g)', labelStyle: TextStyle(color: Colors.white70)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: servingController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Serving Size (g/ml)', labelStyle: TextStyle(color: Colors.white70)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: barcodeController,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Barcode (UPC)', labelStyle: TextStyle(color: Colors.white70)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black),
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) return;

              final item = FoodDbItem(
                id: existing?.id ?? const Uuid().v4(),
                name: name,
                brand: brandController.text.trim(),
                calories: double.tryParse(caloriesController.text.trim()) ?? 0.0,
                protein: double.tryParse(proteinController.text.trim()) ?? 0.0,
                carbs: double.tryParse(carbsController.text.trim()) ?? 0.0,
                fat: double.tryParse(fatController.text.trim()) ?? 0.0,
                servingSize: double.tryParse(servingController.text.trim()) ?? 100.0,
                servingUnit: 'g',
                barcode: barcodeController.text.trim(),
                isVerified: true,
                updatedAt: DateTime.now(),
              );

              await _repository.saveGlobalFood(item);
              if (mounted) Navigator.pop(ctx);
              _fetchFoods();
            },
            child: Text(existing == null ? 'Add Food' : 'Save Changes'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteFood(String id) async {
    await _repository.deleteGlobalFood(id);
    _fetchFoods();
  }

  @override
  Widget build(BuildContext context) {
    final filteredFoods = _foods.where((f) {
      final q = _searchQuery.toLowerCase();
      return f.name.toLowerCase().contains(q) || f.brand.toLowerCase().contains(q) || f.barcode.contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Global Food Database Management',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  Text(
                    'Manage verified nutrition database items available to all mobile app users.',
                    style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.6)),
                  ),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black),
                icon: const Icon(LucideIcons.plus, size: 18),
                label: const Text('Add Verified Food'),
                onPressed: () => _openFoodDialog(),
              ),
            ],
          ),
          const SizedBox(height: 20),

          TextField(
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search food item by name, brand, or barcode...',
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(LucideIcons.search, color: Colors.white38),
              filled: true,
              fillColor: const Color(0xFF1E293B),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
          const SizedBox(height: 20),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : filteredFoods.isEmpty
                    ? Center(
                        child: Text(
                          _foods.isEmpty ? 'No global food database entries found.' : 'No foods match search criteria.',
                          style: const TextStyle(color: Colors.white54),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filteredFoods.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) {
                          final food = filteredFoods[i];
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white.withOpacity(0.06)),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.primary.withOpacity(0.15),
                                  child: const Icon(LucideIcons.utensils, color: AppColors.primary, size: 20),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            food.name,
                                            style: const TextStyle(
                                                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                                          ),
                                          if (food.brand.isNotEmpty) ...[
                                            const SizedBox(width: 8),
                                            Text(
                                              '(${food.brand})',
                                              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Per ${food.servingSize.toInt()}${food.servingUnit}: ${food.calories.toInt()} kcal | P: ${food.protein}g | C: ${food.carbs}g | F: ${food.fat}g',
                                        style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(LucideIcons.edit2, color: Colors.white70, size: 18),
                                  onPressed: () => _openFoodDialog(food),
                                ),
                                IconButton(
                                  icon: const Icon(LucideIcons.trash2, color: AppColors.error, size: 18),
                                  onPressed: () => _deleteFood(food.id),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
