import 'package:flutter/material.dart';

class AppConstants {
  // ========== SUPABASE CONFIGURATION (FREE TIER) ==========
  // Replace these with your actual Supabase project credentials
  // Sign up at: https://supabase.com (Free forever tier)
  static const String supabaseUrl = 'https://neswfhoffocnyzlhmksb.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5lc3dmaG9mZm9jbnl6bGhta3NiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMyNzY4MzAsImV4cCI6MjA5ODg1MjgzMH0.biMqkboaWNbfU6gm6jwdP9sRMczQcQ8RyoSdAoo48Ro';
  
  // ========== APP INFO ==========
  static const String appName = 'Book Depot';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Your One-Stop Book Store';
  
  // ========== COLORS (Modern E-commerce Palette) ==========
  static const Color primaryColor = Color(0xFF1A1A2E);      // Deep Navy
  static const Color secondaryColor = Color(0xFF16213E);      // Dark Blue
  static const Color accentColor = Color(0xFFE94560);         // Coral Red
  static const Color successColor = Color(0xFF4CAF50);      // Green
  static const Color warningColor = Color(0xFFFFA726);        // Orange
  static const Color errorColor = Color(0xFFE53935);        // Red
  static const Color backgroundColor = Color(0xFFF5F5F5);   // Light Gray
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color dividerColor = Color(0xFFE5E7EB);
  
  // ========== PADDING & SPACING ==========
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double cardBorderRadius = 16.0;
  
  // ========== ANIMATION DURATIONS ==========
  static const Duration defaultAnimation = Duration(milliseconds: 300);
  static const Duration fastAnimation = Duration(milliseconds: 150);
  static const Duration slowAnimation = Duration(milliseconds: 500);
  
  // ========== ORDER STATUS COLORS ==========
  static const Map<String, Color> orderStatusColors = {
    'pending': Color(0xFFFFA726),
    'confirmed': Color(0xFF42A5F5),
    'processing': Color(0xFFAB47BC),
    'shipped': Color(0xFF5C6BC0),
    'delivered': Color(0xFF66BB6A),
    'cancelled': Color(0xFFEF5350),
  };
  
  // ========== DELIVERY ==========
  static const double freeDeliveryThreshold = 500.0;
  static const double deliveryFee = 50.0;
  
  // ========== ROLES ==========
  static const String roleCustomer = 'customer';
  static const String roleAdmin = 'admin';
  
  // ========== TABLE NAMES (Supabase) ==========
  static const String usersTable = 'users';
  static const String productsTable = 'products';
  static const String categoriesTable = 'categories';
  static const String ordersTable = 'orders';
  static const String orderItemsTable = 'order_items';
  static const String cartTable = 'carts';
  
  // ========== STORAGE BUCKET ==========
  static const String productImagesBucket = 'product-images';
  static const String categoryIconsBucket = 'category-icons';
}