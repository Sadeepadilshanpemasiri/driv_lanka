import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _supabase = Supabase.instance.client;

class ProfileService {
  static final ImagePicker _picker = ImagePicker();

  /// 📸 Pick image from gallery or camera
  static Future<File?> pickImage({bool fromCamera = false}) async {
    final XFile? file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 75,
    );
    if (file == null) return null;
    return File(file.path);
  }

  /// ☁️ Upload file to Supabase Storage and return its public URL
  static Future<String?> uploadAvatar(File file, String userId) async {
    try {
      final ext = file.path.split('.').last;
      final path = 'avatars/$userId.$ext';

      // Upload file (upsert = true allows overwrite)
      await _supabase.storage.from('avatars').upload(
            path,
            file,
            fileOptions: const FileOptions(upsert: true),
          );

      // Get public URL
      final publicUrl =
          _supabase.storage.from('avatars').getPublicUrl(path);

      return publicUrl;
    } catch (e) {
      debugPrint('❌ Error uploading avatar: $e');
      return null;
    }
  }

  /// 🧍 Upsert (insert or update) user profile
  static Future<void> upsertProfile({
    required String userId,
    required String username,
    required String? avatarUrl,
  }) async {
    try {
      await _supabase.from('profiles').upsert({
        'id': userId,
        'username': username,
        'avatar_url': avatarUrl,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('❌ Error upserting profile: $e');
    }
  }

  /// 🔍 Fetch a single user profile
  static Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    try {
      final Map<String, dynamic>? data = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle() as Map<String, dynamic>?;

      return data;
    } catch (e) {
      debugPrint('❌ Error fetching profile: $e');
      return null;
    }
  }
}
