import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../core/theme.dart';
import '../services/admin_firestore_service.dart';

class FoodsView extends StatefulWidget {
  const FoodsView({super.key});

  @override
  State<FoodsView> createState() => _FoodsViewState();
}

class _FoodsViewState extends State<FoodsView> {
  final AdminFirestoreService _firestoreService = AdminFirestoreService();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFoodDialog({DocumentSnapshot<Map<String, dynamic>>? foodDoc}) {
    final isEditing = foodDoc != null;
    final data = foodDoc?.data() ?? {};

    final nameCtrl = TextEditingController(text: data['name'] ?? '');
    final categoryCtrl = TextEditingController(text: data['category'] ?? 'General');
    final calCtrl = TextEditingController(text: (data['calories'] ?? data['nutrition']?['calories'] ?? 100).toString());
    final pCtrl = TextEditingController(text: (data['protein'] ?? data['nutrition']?['protein'] ?? 10).toString());
    final cCtrl = TextEditingController(text: (data['carbs'] ?? data['nutrition']?['carbs'] ?? 10).toString());
    final fCtrl = TextEditingController(text: (data['fat'] ?? data['nutrition']?['fat'] ?? 5).toString());
    final servingCtrl = TextEditingController(text: (data['servingGrams'] ?? 100).toString());
    final barcodeCtrl = TextEditingController(text: data['barcode'] ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(isEditing ? LucideIcons.pencil : LucideIcons.plusCircle, color: AdminTheme.emerald),
            const SizedBox(width: 10),
            Text(isEditing ? 'Edit Global Food' : 'Add New Global Food'),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Food Name')),
                const SizedBox(height: 12),
                TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Category')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: calCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Calories (kcal)'))),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: pCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Protein (g)'))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: cCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Carbs (g)'))),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: fCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Fat (g)'))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: servingCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Serving Size (g)'))),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: barcodeCtrl, decoration: const InputDecoration(labelText: 'Barcode (UPC/EAN)'))),
                  ],
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AdminTheme.emerald, foregroundColor: AdminTheme.textOnEmerald),
            onPressed: () async {
              final payload = {
                'name': nameCtrl.text.trim(),
                'category': categoryCtrl.text.trim(),
                'calories': double.tryParse(calCtrl.text) ?? 0,
                'protein': double.tryParse(pCtrl.text) ?? 0,
                'carbs': double.tryParse(cCtrl.text) ?? 0,
                'fat': double.tryParse(fCtrl.text) ?? 0,
                'servingGrams': double.tryParse(servingCtrl.text) ?? 100,
                'barcode': barcodeCtrl.text.trim(),
                'nutrition': {
                  'calories': double.tryParse(calCtrl.text) ?? 0,
                  'protein': double.tryParse(pCtrl.text) ?? 0,
                  'carbs': double.tryParse(cCtrl.text) ?? 0,
                  'fat': double.tryParse(fCtrl.text) ?? 0,
                  'servingGrams': double.tryParse(servingCtrl.text) ?? 100,
                },
              };

              Navigator.pop(ctx);
              if (isEditing) {
                await _firestoreService.updateFood(foodDoc.id, payload);
              } else {
                await _firestoreService.addFood(payload);
              }

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isEditing ? 'Updated food entry.' : 'Added new food entry.')),
                );
              }
            },
            child: Text(isEditing ? 'Save Changes' : 'Add Food'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Global Foods Database', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 26)),
                  const SizedBox(height: 4),
                  Text('Manage verified USDA and custom food items accessible by all app users', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AdminTheme.emerald,
                  foregroundColor: AdminTheme.textOnEmerald,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(LucideIcons.plus, size: 18),
                label: const Text('Add Global Food', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () => _showFoodDialog(),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Search input
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
            style: const TextStyle(color: AdminTheme.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search food by name, category, or barcode...',
              prefixIcon: const Icon(LucideIcons.search, color: AdminTheme.textSecondary),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(LucideIcons.x, color: AdminTheme.textSecondary),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 24),

          // Food Table
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _firestoreService.streamFoods(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator(color: AdminTheme.emerald)));
              }

              final docs = snapshot.data?.docs ?? [];
              final filteredDocs = docs.where((doc) {
                final d = doc.data();
                final name = (d['name'] ?? '').toString().toLowerCase();
                final cat = (d['category'] ?? '').toString().toLowerCase();
                final barcode = (d['barcode'] ?? '').toString().toLowerCase();
                return _searchQuery.isEmpty || name.contains(_searchQuery) || cat.contains(_searchQuery) || barcode.contains(_searchQuery);
              }).toList();

              if (filteredDocs.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(LucideIcons.salad, size: 48, color: AdminTheme.textTertiary),
                          SizedBox(height: 12),
                          Text('No food items found matching query', style: TextStyle(color: AdminTheme.textSecondary, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return Card(
                child: SizedBox(
                  width: double.infinity,
                  child: DataTable(
                    columnSpacing: 20,
                    horizontalMargin: 20,
                    columns: const [
                      DataColumn(label: Text('Food Item', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Category', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Calories', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Macros (P/C/F)', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Barcode', style: TextStyle(fontWeight: FontWeight.bold))),
                      DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                    ],
                    rows: filteredDocs.map((doc) {
                      final d = doc.data();
                      final name = (d['name'] ?? 'Unnamed Food').toString();
                      final category = (d['category'] ?? 'General').toString();
                      final cal = (d['calories'] ?? d['nutrition']?['calories'] ?? 0).toInt();
                      final p = (d['protein'] ?? d['nutrition']?['protein'] ?? 0).toInt();
                      final c = (d['carbs'] ?? d['nutrition']?['carbs'] ?? 0).toInt();
                      final f = (d['fat'] ?? d['nutrition']?['fat'] ?? 0).toInt();
                      final barcode = (d['barcode'] ?? 'N/A').toString();

                      return DataRow(
                        cells: [
                          DataCell(Text(name, style: const TextStyle(color: AdminTheme.textPrimary, fontWeight: FontWeight.w600))),
                          DataCell(Text(category, style: const TextStyle(color: AdminTheme.textSecondary))),
                          DataCell(Text('$cal kcal', style: const TextStyle(color: AdminTheme.warning, fontWeight: FontWeight.bold))),
                          DataCell(Text('P: ${p}g • C: ${c}g • F: ${f}g', style: const TextStyle(color: AdminTheme.textSecondary, fontSize: 12))),
                          DataCell(Text(barcode.isEmpty ? 'N/A' : barcode, style: const TextStyle(color: AdminTheme.textTertiary, fontSize: 12))),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Edit Food',
                                  icon: const Icon(LucideIcons.pencil, color: AdminTheme.emerald, size: 18),
                                  onPressed: () => _showFoodDialog(foodDoc: doc),
                                ),
                                IconButton(
                                  tooltip: 'Delete Food',
                                  icon: const Icon(LucideIcons.trash2, color: AdminTheme.error, size: 18),
                                  onPressed: () async {
                                    await _firestoreService.deleteFood(doc.id);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deleted $name')));
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
