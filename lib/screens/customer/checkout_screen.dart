import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import 'order_success_screen.dart';
import '../../utils/helpers.dart';        // ✅ YEH ADD KARO
import '../../utils/validators.dart';     // ✅ YEH ADD KARO
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  Address? _selectedAddress;
  final _instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  void _loadAddresses() {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null && user.addresses.isNotEmpty) {
      _selectedAddress = user.addresses.firstWhere(
        (a) => a.isDefault,
        orElse: () => user.addresses.first,
      );
    }
  }

  Future<void> _placeOrder() async {
    if (_selectedAddress == null) {
      Helpers.showSnackBar(context, 'Please select a delivery address', isError: true);
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final cartProvider = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();

    final order = await orderProvider.placeOrder(
      userId: authProvider.currentUser!.id,
      userName: authProvider.currentUser!.name,
      userPhone: authProvider.currentUser!.phone,
      items: cartProvider.items,
      subtotal: cartProvider.subtotal,
      shippingAddress: _selectedAddress!.fullAddress,
      landmark: _selectedAddress!.landmark,
      deliveryInstructions: _instructionsController.text.isNotEmpty
          ? _instructionsController.text
          : null,
    );

    if (!mounted) return;

    if (order != null) {
      cartProvider.clearCart();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(order: order),
        ),
        (route) => route.isFirst,
      );
    } else {
      Helpers.showSnackBar(context, 'Failed to place order. Try again.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Summary
              Text(
                'Order Summary',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ...cartProvider.items.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Text('${item.quantity}x'),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  Helpers.formatCurrency(item.total),
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          )),
                      const Divider(height: 24),
                      _buildPriceRow('Subtotal', cartProvider.subtotal),
                      _buildPriceRow(
                        'Delivery',
                        cartProvider.deliveryFee,
                        isFree: cartProvider.deliveryFee == 0,
                      ),
                      const Divider(height: 24),
                      _buildPriceRow('Total', cartProvider.total, isTotal: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Delivery Address
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Delivery Address',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  TextButton(
                    onPressed: () => _showAddAddressDialog(context),
                    child: const Text('Add New'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (user?.addresses.isEmpty ?? true)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppConstants.warningColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppConstants.warningColor),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: AppConstants.warningColor),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No addresses found. Please add a delivery address.',
                          style: TextStyle(color: AppConstants.warningColor),
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...user!.addresses.map((address) => GestureDetector(
                      onTap: () => setState(() => _selectedAddress = address),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _selectedAddress == address
                              ? AppConstants.accentColor.withOpacity(0.1)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedAddress == address
                                ? AppConstants.accentColor
                                : AppConstants.dividerColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _selectedAddress == address
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: _selectedAddress == address
                                  ? AppConstants.accentColor
                                  : AppConstants.textLight,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    address.label,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    address.fullAddress,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
              const SizedBox(height: 24),

              // Delivery Instructions
              CustomTextField(
                label: 'Delivery Instructions (Optional)',
                hint: 'e.g., Leave at door, Call before delivery',
                controller: _instructionsController,
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Payment Method
              Text(
                'Payment Method',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppConstants.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppConstants.successColor),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppConstants.successColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.money, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Cash on Delivery',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Pay when you receive your order',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.check_circle, color: AppConstants.successColor),
                  ],
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: CustomButton(
            text: 'Place Order - ${Helpers.formatCurrency(cartProvider.total)}',
            onPressed: _placeOrder,
          ),
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {bool isTotal = false, bool isFree = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            isFree ? 'FREE' : Helpers.formatCurrency(amount),
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              fontSize: isTotal ? 18 : 14,
              color: isTotal ? AppConstants.accentColor : null,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddAddressDialog(BuildContext context) {
    // Implementation for adding new address
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const AddAddressSheet(),
    );
  }
}

class AddAddressSheet extends StatefulWidget {
  const AddAddressSheet({super.key});

  @override
  State<AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _landmarkController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pincodeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Add New Address',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Label',
                hint: 'e.g., Home, Office',
                controller: _labelController,
                validator: (v) => Validators.validateRequired(v, 'Label'),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Address Line 1',
                hint: 'Street address',
                controller: _address1Controller,
                validator: (v) => Validators.validateRequired(v, 'Address'),
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Address Line 2 (Optional)',
                hint: 'Apartment, suite, etc.',
                controller: _address2Controller,
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Landmark (Optional)',
                hint: 'Nearby landmark',
                controller: _landmarkController,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'City',
                      controller: _cityController,
                      validator: (v) => Validators.validateRequired(v, 'City'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'State',
                      controller: _stateController,
                      validator: (v) => Validators.validateRequired(v, 'State'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomTextField(
                label: 'Pincode',
                controller: _pincodeController,
                keyboardType: TextInputType.number,
                validator: (v) => Validators.validateRequired(v, 'Pincode'),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Save Address',
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;
                  
                  final newAddress = Address(
                    label: _labelController.text,
                    addressLine1: _address1Controller.text,
                    addressLine2: _address2Controller.text.isEmpty ? null : _address2Controller.text,
                    landmark: _landmarkController.text.isEmpty ? null : _landmarkController.text,
                    city: _cityController.text,
                    state: _stateController.text,
                    pincode: _pincodeController.text,
                  );
                  
                  final authProvider = context.read<AuthProvider>();
                  final currentAddresses = authProvider.currentUser?.addresses ?? [];
                  await authProvider.updateProfile(
                    addresses: [...currentAddresses, newAddress],
                  );
                  
                  if (mounted) {
                    Navigator.pop(context);
                    Helpers.showSnackBar(context, 'Address added successfully!');
                  }
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}