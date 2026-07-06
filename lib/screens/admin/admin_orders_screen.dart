import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../utils/helpers.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    context.read<OrderProvider>().fetchAllOrders();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final filteredOrders = _selectedFilter == 'all'
        ? orderProvider.orders
        : orderProvider.orders.where((o) => o.status == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Orders'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('All', 'all'),
                _buildFilterChip('Pending', 'pending'),
                _buildFilterChip('Confirmed', 'confirmed'),
                _buildFilterChip('Processing', 'processing'),
                _buildFilterChip('Shipped', 'shipped'),
                _buildFilterChip('Delivered', 'delivered'),
              ],
            ),
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredOrders.length,
        itemBuilder: (context, index) {
          final order = filteredOrders[index];
          return _buildOrderCard(context, order);
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => setState(() => _selectedFilter = value),
        selectedColor: AppConstants.accentColor,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppConstants.textPrimary,
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order) {
    final statusColor = Helpers.getStatusColor(order.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order.id.substring(order.id.length - 6)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    order.userName,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                Helpers.capitalize(order.status),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${Helpers.formatDate(order.createdAt)} • ${Helpers.formatCurrency(order.total)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Items
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Text('${item.quantity}x'),
                          const SizedBox(width: 8),
                          Expanded(child: Text(item.name)),
                          Text(Helpers.formatCurrency(item.total)),
                        ],
                      ),
                    )),
                const Divider(),
                // Address
                Text('Delivery Address:', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(order.shippingAddress, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 16),
                // Actions
                if (order.status != 'delivered' && order.status != 'cancelled')
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatusButton(
                          context,
                          order,
                          _getNextStatus(order.status),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _updateStatus(order.id, 'cancelled'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppConstants.errorColor,
                          ),
                          child: const Text('Cancel'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getNextStatus(String currentStatus) {
    switch (currentStatus) {
      case 'pending':
        return 'confirmed';
      case 'confirmed':
        return 'processing';
      case 'processing':
        return 'shipped';
      case 'shipped':
        return 'delivered';
      default:
        return currentStatus;
    }
  }

  Widget _buildStatusButton(BuildContext context, OrderModel order, String nextStatus) {
    final labels = {
      'confirmed': 'Confirm Order',
      'processing': 'Start Processing',
      'shipped': 'Mark Shipped',
      'delivered': 'Mark Delivered',
    };

    return ElevatedButton(
      onPressed: () => _updateStatus(order.id, nextStatus),
      child: Text(labels[nextStatus] ?? 'Update'),
    );
  }

  Future<void> _updateStatus(String orderId, String status) async {
    final success = await context.read<OrderProvider>().updateOrderStatus(orderId, status);
    if (mounted) {
      if (success) {
        Helpers.showSnackBar(context, 'Order status updated!');
      } else {
        Helpers.showSnackBar(context, 'Failed to update status', isError: true);
      }
    }
  }
}