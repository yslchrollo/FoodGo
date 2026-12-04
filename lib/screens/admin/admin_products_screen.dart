import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_state.dart';
import '../../widgets/food_image.dart';
import '../../widgets/status_badge.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<AppState>().products;

    return Scaffold(
      appBar: AppBar(title: const Text('Food Product Monitoring')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: FoodImage(
                imagePath: product.imagePath,
                width: 56,
                height: 56,
                borderRadius: BorderRadius.circular(10),
              ),
              title: Text(
                product.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                '${product.vendorName}\n${product.category} • ₱${product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              isThreeLine: true,
              trailing: AvailabilityBadge(isAvailable: product.isAvailable),
            ),
          );
        },
      ),
    );
  }
}
