import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/order_model.dart';
import '../../providers/app_state.dart';
import '../../widgets/status_badge.dart';
import 'vendor_order_details_screen.dart';

class VendorDashboardScreen extends StatelessWidget {
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenProducts;

  const VendorDashboardScreen({
    super.key,
    required this.onOpenOrders,
    required this.onOpenProducts,
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final vendor = state.currentVendor;
    if (vendor == null) {
      return const Scaffold(body: Center(child: Text('No vendor assigned.')));
    }

    final products = state.productsByVendor(vendor.id);
    final orders = state.ordersByVendor(vendor.id);
    final pendingCount =
        orders.where((o) => o.status == OrderStatus.pending).length;
    final activeCount =
        orders.where((o) => o.status != OrderStatus.delivered).length;
    final totalSales = orders.fold(0.0, (sum, o) => sum + o.totalAmount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendor Dashboard'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.storefront_rounded,
                      color: AppTheme.primaryOrange,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vendor.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          vendor.stallLocation,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: vendor.isOpen,
                    activeTrackColor: AppTheme.successGreen,
                    onChanged: (v) => state.toggleVendorOpen(vendor.id, v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              _MetricCard(
                label: 'Pending Orders',
                value: '$pendingCount',
                icon: Icons.pending_actions_rounded,
                color: AppTheme.warningAmber,
                onTap: onOpenOrders,
              ),
              _MetricCard(
                label: 'Active Orders',
                value: '$activeCount',
                icon: Icons.soup_kitchen_rounded,
                color: AppTheme.infoBlue,
                onTap: onOpenOrders,
              ),
              _MetricCard(
                label: 'Menu Products',
                value: '${products.length}',
                icon: Icons.fastfood_rounded,
                color: AppTheme.primaryOrange,
                onTap: onOpenProducts,
              ),
              _MetricCard(
                label: 'Total Sales',
                value: '₱${totalSales.toStringAsFixed(0)}',
                icon: Icons.payments_rounded,
                color: AppTheme.successGreen,
                onTap: onOpenOrders,
              ),
            ],
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Incoming Orders',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: onOpenOrders,
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (orders.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('No incoming orders yet.')),
              ),
            )
          else
            ...orders.take(4).map(
                  (order) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        title: Text(
                          '${order.id} • ${order.customerName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          '${order.items.length} item(s) • ${order.deliveryLocation}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: StatusBadge(status: order.status),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  VendorOrderDetailsScreen(orderId: order.id),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
