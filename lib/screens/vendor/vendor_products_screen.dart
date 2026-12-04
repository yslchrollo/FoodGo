import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_state.dart';
import '../../widgets/food_image.dart';
import '../../widgets/status_badge.dart';
import 'add_edit_product_screen.dart';

class VendorProductsScreen extends StatelessWidget {
  const VendorProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final vendor = state.currentVendor;
    if (vendor == null) {
      return const Scaffold(body: Center(child: Text('No vendor assigned.')));
    }
    final products = state.productsByVendor(vendor.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Food Product Management')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryOrange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Product'),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditProductScreen(vendor: vendor),
            ),
          );
        },
      ),
      body: products.isEmpty
          ? const Center(child: Text('No products yet. Tap + Add Product.'))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        FoodImage(
                          imagePath: product.imagePath,
                          width: 72,
                          height: 72,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${product.category} • ₱${product.price.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.primaryOrange,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              AvailabilityBadge(isAvailable: product.isAvailable),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            IconButton(
                              tooltip: 'Edit Product',
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: AppTheme.infoBlue,
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddEditProductScreen(
                                      vendor: vendor,
                                      product: product,
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              tooltip: 'Delete Product',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppTheme.dangerRed,
                              ),
                              onPressed: () => state.deleteProduct(product.id),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
