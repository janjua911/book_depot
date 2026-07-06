import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../constants/app_constants.dart';
import '../../models/order_model.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import 'customer_home_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final OrderModel order;

  const OrderSuccessScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Success Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppConstants.successColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 80,
                  color: AppConstants.successColor,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Order Placed!',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Your order has been placed successfully. You will pay cash on delivery.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              // Order Details Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppConstants.dividerColor),
                ),
                child: Column(
                  children: [
                    _buildDetailRow('Order ID', '#${order.id.substring(order.id.length - 6)}'),
                    const Divider(height: 20),
                    _buildDetailRow('Amount', Helpers.formatCurrency(order.total)),
                    const Divider(height: 20),
                    _buildDetailRow('Payment', 'Cash on Delivery'),
                    const Divider(height: 20),
                    _buildDetailRow('Status', 'Pending', isStatus: true),
                  ],
                ),
              ),
              const Spacer(),

              // Buttons
              CustomButton(
                text: 'Track Order',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Continue Shopping',
                isOutlined: true,
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isStatus = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppConstants.textSecondary),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isStatus ? AppConstants.warningColor : AppConstants.textPrimary,
          ),
        ),
      ],
    );
  }
}