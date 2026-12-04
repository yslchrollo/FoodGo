import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/constants/school_locations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_state.dart';
import 'food_menu_screen.dart';

class FoodCategoriesScreen extends StatelessWidget {
  const FoodCategoriesScreen({super.key});

  IconData _iconForCategory(String category) {
    return switch (category) {
      'Rice Meals' => Icons.rice_bowl_rounded,
      'Snacks' => Icons.bakery_dining_rounded,
      'Noodles' => Icons.ramen_dining_rounded,
      'Burgers' => Icons.lunch_dining_rounded,
      'Drinks' => Icons.local_drink_rounded,
      _ => Icons.restaurant_menu_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<AppState>().activeProducts;
    final categories = SchoolConstants.foodCategories
        .where((c) => c != 'All')
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Food Categories')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.15,
        ),
        itemBuilder: (context, index) {
          final category = categories[index];
          final count = products.where((p) => p.category == category).length;
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FoodMenuScreen(initialCategory: category),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _iconForCategory(category),
                        color: AppTheme.primaryOrange,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      category,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$count ${count == 1 ? 'item' : 'items'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
