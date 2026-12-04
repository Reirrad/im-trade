import 'dart:typed_data';

import 'package:im_trade/core/constants/supabase_constants.dart';
import 'package:im_trade/models/profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<ProfileModel> getCurrentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');
    final data = await _client.from('profiles').select().eq('id', user.id).single();
    return ProfileModel.fromMap(data);
  }

  Future<void> updateProfile({required String fullName, required String username, required String phoneNumber}) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');
    await _client.from('profiles').update({
      'full_name': fullName.trim(),
      'username': username.trim(),
      'phone_number': phoneNumber.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', user.id);
  }

  /// Uploads a new profile picture, saves its URL on the profile and removes
  /// the previous file. Returns the new public URL.
  Future<String> uploadProfileImage({
    required Uint8List bytes,
    required String extension,
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');

    final ext = extension.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    final safeExt = (ext == 'png' || ext == 'webp') ? ext : 'jpg';
    final contentType = safeExt == 'jpg' ? 'image/jpeg' : 'image/$safeExt';
    final path = '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.$safeExt';
    final bucket = _client.storage.from(SupabaseConstants.profileImagesBucket);

    final old = await _client
        .from('profiles')
        .select('profile_image_url')
        .eq('id', user.id)
        .maybeSingle();

    await bucket.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType, upsert: false),
    );
    final url = bucket.getPublicUrl(path);

    try {
      await _client.from('profiles').update({
        'profile_image_url': url,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', user.id);
    } catch (_) {
      await bucket.remove([path]);
      rethrow;
    }

    await _removeStoredFile(old?['profile_image_url'] as String?);
    return url;
  }

  Future<void> removeProfileImage() async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');
    final old = await _client
        .from('profiles')
        .select('profile_image_url')
        .eq('id', user.id)
        .maybeSingle();
    await _client.from('profiles').update({
      'profile_image_url': null,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', user.id);
    await _removeStoredFile(old?['profile_image_url'] as String?);
  }

  Future<void> _removeStoredFile(String? url) async {
    if (url == null || url.isEmpty) return;
    final marker = '/storage/v1/object/public/${SupabaseConstants.profileImagesBucket}/';
    final index = url.indexOf(marker);
    if (index < 0) return;
    final path = Uri.decodeComponent(url.substring(index + marker.length));
    try {
      await _client.storage
          .from(SupabaseConstants.profileImagesBucket)
          .remove([path]);
    } catch (_) {
      // An orphaned old file is harmless.
    }
  }
}
