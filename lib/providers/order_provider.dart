import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';
import '../models/order_model.dart';
import '../models/cart_model.dart';

class OrderProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  List<OrderModel> _orders = [];
  List<OrderModel> _userOrders = [];
  OrderModel? _selectedOrder;
  bool _isLoading = false;
  String? _error;

  List<OrderModel> get orders => _orders;
  List<OrderModel> get userOrders => _userOrders;
  OrderModel? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchAllOrders({String? status}) async {
    _setLoading(true);
    try {
      PostgrestList response;
      
      if (status != null && status.isNotEmpty && status != 'all') {
        response = await _supabase
            .from(AppConstants.ordersTable)
            .select('*, order_items(*)')
            .eq('status', status)
            .order('created_at', ascending: false);
      } else {
        response = await _supabase
            .from(AppConstants.ordersTable)
            .select('*, order_items(*)')
            .order('created_at', ascending: false);
      }

      _orders = response
          .map((e) => OrderModel.fromJson(e))
          .toList();
      _error = null;
    } catch (e) {
      _error = 'Failed to load orders: $e';
      debugPrint(_error);
    }
    _setLoading(false);
  }

  Future<void> fetchUserOrders(String userId) async {
    _setLoading(true);
    try {
      final response = await _supabase
          .from(AppConstants.ordersTable)
          .select('*, order_items(*)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      _userOrders = response
          .map((e) => OrderModel.fromJson(e))
          .toList();
      _error = null;
    } catch (e) {
      _error = 'Failed to load orders: $e';
      debugPrint(_error);
    }
    _setLoading(false);
  }

  Future<OrderModel?> placeOrder({
    required String userId,
    required String userName,
    required String userPhone,
    required List<CartItem> items,
    required double subtotal,
    required String shippingAddress,
    String? landmark,
    String? deliveryInstructions,
  }) async {
    _setLoading(true);
    try {
      final deliveryFee = subtotal >= AppConstants.freeDeliveryThreshold ? 0.0 : AppConstants.deliveryFee;
      final total = subtotal + deliveryFee;
      final now = DateTime.now();
      final orderId = DateTime.now().millisecondsSinceEpoch.toString();

      final orderData = {
        'id': orderId,
        'user_id': userId,
        'user_name': userName,
        'user_phone': userPhone,
        'subtotal': subtotal,
        'delivery_fee': deliveryFee,
        'total': total,
        'shipping_address': shippingAddress,
        'landmark': landmark,
        'delivery_instructions': deliveryInstructions,
        'status': 'pending',
        'payment_method': 'cod',
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      await _supabase.from(AppConstants.ordersTable).insert(orderData);

      final orderItems = items.map((item) => ({
        'order_id': orderId,
        'product_id': item.productId,
        'name': item.name,
        'price': item.price,
        'quantity': item.quantity,
        'image': item.image,
      })).toList();

      await _supabase.from(AppConstants.orderItemsTable).insert(orderItems);

      for (final item in items) {
        final product = await _supabase
            .from(AppConstants.productsTable)
            .select('stock_quantity')
            .eq('id', item.productId)
            .single();

        final currentStock = product['stock_quantity'] as int;
        final newStock = currentStock - item.quantity;
        
        await _supabase
            .from(AppConstants.productsTable)
            .update({'stock_quantity': newStock})
            .eq('id', item.productId);
      }

      final response = await _supabase
          .from(AppConstants.ordersTable)
          .select('*, order_items(*)')
          .eq('id', orderId)
          .single();

      final order = OrderModel.fromJson(response);
      _userOrders.insert(0, order);
      _error = null;
      _setLoading(false);
      return order;
    } catch (e) {
      _error = 'Failed to place order: $e';
      debugPrint(_error);
      _setLoading(false);
      return null;
    }
  }

  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    _setLoading(true);
    try {
      final updates = {
        'status': newStatus,
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (newStatus == 'delivered') {
        updates['delivered_at'] = DateTime.now().toIso8601String();
      }

      await _supabase
          .from(AppConstants.ordersTable)
          .update(updates)
          .eq('id', orderId);

      if (newStatus == 'cancelled') {
        final order = await _supabase
            .from(AppConstants.ordersTable)
            .select('*, order_items(*)')
            .eq('id', orderId)
            .single();

        final items = (order['order_items'] as List<dynamic>);
        for (final item in items) {
          final productId = item['product_id'];
          final quantity = item['quantity'] as int;
          
          final product = await _supabase
              .from(AppConstants.productsTable)
              .select('stock_quantity')
              .eq('id', productId)
              .single();
          
          final currentStock = product['stock_quantity'] as int;
          
          await _supabase
              .from(AppConstants.productsTable)
              .update({'stock_quantity': currentStock + quantity})
              .eq('id', productId);
        }
      }

      await fetchAllOrders();
      _setLoading(false);
      return true;
    } catch (e) {
      _error = 'Failed to update order: $e';
      debugPrint(_error);
      _setLoading(false);
      return false;
    }
  }

  void selectOrder(OrderModel? order) {
    _selectedOrder = order;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}