import 'package:supabase_flutter/supabase_flutter.dart';

class MarketplaceActivityService {
  MarketplaceActivityService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<void> recordProductView(String productId) =>
      _record(productId, 'view');

  Future<void> recordWhatsAppContact(String productId) =>
      _record(productId, 'whatsapp_contact');

  Future<void> _record(String productId, String type) async {
    final user = _client.auth.currentUser;
    if (user == null || productId.isEmpty) return;

    try {
      await _client.rpc(
        'record_product_interaction',
        params: {
          'p_product_id': productId,
          'p_interaction_type': type,
        },
      );
    } catch (_) {
      // Analytics must never prevent a buyer from opening a listing or WhatsApp.
    }
  }
}
