import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class PhotoApi {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<Map<String, dynamic>>> fetchPhotos() async {
    final res = await _client
        .from('food_photos')
        .select()
        .order('created_at', ascending: false);

    return (res as List).cast<Map<String, dynamic>>();
  }

  Future<String> uploadToStorageAndInsertRow({
    required File file,
    String? caption,
    String uploadedBy = 'Anonymous',
  }) async {
    final ext = file.path.split('.').last.toLowerCase();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    final storagePath = 'uploads/$fileName';

    await _client.storage.from('food-photos').upload(
          storagePath,
          file,
          fileOptions: const FileOptions(upsert: true),
        );

    final publicUrl =
        _client.storage.from('food-photos').getPublicUrl(storagePath);

    await _client.from('food_photos').insert({
      'image_url': publicUrl,
      'caption': caption,
      'uploaded_by': uploadedBy,
    });

    return publicUrl;
  }
}
