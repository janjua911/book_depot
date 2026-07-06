import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';

class StorageService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();

  // ========== FREE IMAGE HOSTING VIA SUPABASE ==========
  // Supabase gives 1GB FREE storage (vs Firebase paid)
  
  Future<File?> pickImage({bool fromCamera = false}) async {
    try {
      final source = fromCamera ? ImageSource.camera : ImageSource.gallery;
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85, // Compress to save bandwidth
      );
      return pickedFile != null ? File(pickedFile.path) : null;
    } catch (e) {
      debugPrint('Image picker error: $e');
      return null;
    }
  }

  Future<String?> uploadProductImage(File imageFile, String productId) async {
    try {
      final fileName = 'product_${productId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = 'products/$fileName';
      
      await _supabase.storage
          .from(AppConstants.productImagesBucket)
          .upload(filePath, imageFile);
      
      // Get public URL
      final imageUrl = _supabase.storage
          .from(AppConstants.productImagesBucket)
          .getPublicUrl(filePath);
      
      return imageUrl;
    } catch (e) {
      debugPrint('Upload error: $e');
      return null;
    }
  }

  Future<List<String>> uploadMultipleImages(List<File> images, String productId) async {
    final List<String> urls = [];
    
    for (int i = 0; i < images.length; i++) {
      final url = await uploadProductImage(images[i], '${productId}_$i');
      if (url != null) urls.add(url);
    }
    
    return urls;
  }

  Future<bool> deleteImage(String imageUrl) async {
    try {
      final path = imageUrl.split('/').last;
      await _supabase.storage
          .from(AppConstants.productImagesBucket)
          .remove(['products/$path']);
      return true;
    } catch (e) {
      debugPrint('Delete error: $e');
      return false;
    }
  }
}