import 'package:supabase_flutter/supabase_flutter.dart';

class ReportService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<void> submit({required String productId, required String reason, String? description}) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('No authenticated user.');
    await _client.from('product_reports').insert({
      'product_id': productId,
      'reporter_id': user.id,
      'reason': reason,
      'description': description?.trim().isEmpty == true ? null : description?.trim(),
    });
  }
}
