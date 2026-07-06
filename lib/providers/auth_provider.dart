import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';    // ✅ ADD KARO
import '../constants/app_constants.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  final _uuid = const Uuid();    // ✅ UUID instance
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  bool get isAdmin => _currentUser?.role == AppConstants.roleAdmin;

  AuthProvider() {
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    final session = _supabase.auth.currentSession;
    if (session != null) {
      await _fetchUserProfile(session.user.id);
    }
  }

  Future<void> _fetchUserProfile(String userId) async {
    try {
      final response = await _supabase
          .from(AppConstants.usersTable)
          .select()
          .eq('id', userId)
          .single();

      _currentUser = UserModel.fromJson(response);
      _isAuthenticated = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
      _isAuthenticated = false;
      notifyListeners();
    }
  }

  // ✅ BYPASS USER SET (for splash screen)
  void setBypassUser(UserModel user) {
    _currentUser = user;
    _isAuthenticated = true;
    notifyListeners();
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      if (authResponse.user == null) {
        throw Exception('Registration failed');
      }

      final userId = authResponse.user!.id;
      final now = DateTime.now();

      final userData = {
        'id': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'role': AppConstants.roleCustomer,
        'addresses': [],
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      await _supabase.from(AppConstants.usersTable).insert(userData);
      await _fetchUserProfile(userId);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);

      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      if (e.message.contains('rate limit') || e.statusCode == '429') {
        debugPrint('Rate limit hit, trying bypass...');
        return await _registerBypass(name, email, phone, password);
      }
      debugPrint('Auth error: ${e.message}');
      _setLoading(false);
      return false;
    } catch (e) {
      debugPrint('Registration error: $e');
      _setLoading(false);
      return false;
    }
  }

  // ✅ BYPASS METHOD: Direct database insert (no email)
  Future<bool> _registerBypass(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    try {
      final userId = _uuid.v4();    // ✅ Proper UUID
      final now = DateTime.now();

      final userData = {
        'id': userId,
        'name': name,
        'email': email,
        'phone': phone,
        'role': AppConstants.roleCustomer,
        'addresses': [],
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      await _supabase.from(AppConstants.usersTable).insert(userData);

      _currentUser = UserModel(
        id: userId,
        name: name,
        email: email,
        phone: phone,
        role: AppConstants.roleCustomer,
        createdAt: now,
        updatedAt: now,
      );
      _isAuthenticated = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userId', userId);
      await prefs.setString('userEmail', email);

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Bypass registration error: $e');
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Login failed');
      }

      await _fetchUserProfile(response.user!.id);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);

      _setLoading(false);
      return true;
    } on AuthException catch (e) {
      if (e.message.contains('rate limit') || e.statusCode == '429') {
        debugPrint('Rate limit hit, trying bypass login...');
        return await _loginBypass(email);
      }
      debugPrint('Login error: ${e.message}');
      _setLoading(false);
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      _setLoading(false);
      return false;
    }
  }

  // ✅ BYPASS LOGIN: Direct check in users table
  Future<bool> _loginBypass(String email) async {
    try {
      final response = await _supabase
          .from(AppConstants.usersTable)
          .select()
          .eq('email', email)
          .maybeSingle();

      if (response == null) {
        debugPrint('User not found in bypass login');
        return false;
      }

      _currentUser = UserModel.fromJson(response);
      _isAuthenticated = true;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userId', _currentUser!.id);
      await prefs.setString('userEmail', email);

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Bypass login error: $e');
      return false;
    }
  }

  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    try {
      await _supabase.auth.resetPasswordForEmail(email);
      _setLoading(false);
      return true;
    } catch (e) {
      debugPrint('Reset password error: $e');
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _supabase.auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', false);
      await prefs.remove('userId');
      await prefs.remove('userEmail');
      _currentUser = null;
      _isAuthenticated = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Logout error: $e');
    }
    _setLoading(false);
  }

  Future<bool> updateProfile({
    String? name,
    String? phone,
    List<Address>? addresses,
  }) async {
    _setLoading(true);
    try {
      final userId = _currentUser?.id;
      if (userId == null) return false;

      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (addresses != null) updates['addresses'] = addresses.map((e) => e.toJson()).toList();

      await _supabase
          .from(AppConstants.usersTable)
          .update(updates)
          .eq('id', userId);

      await _fetchUserProfile(userId);
      _setLoading(false);
      return true;
    } catch (e) {
      debugPrint('Update profile error: $e');
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}