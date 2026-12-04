import 'package:supabase_flutter/supabase_flutter.dart';

class SellerAnalyticsService {
  SellerAnalyticsService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<Map<String, dynamic>> getMyAnalytics() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Please sign in first.');
    }

    final response = await _client.rpc('get_my_seller_analytics');

    if (response is List && response.isNotEmpty) {
      return Map<String, dynamic>.from(response.first as Map);
    }

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }

    throw StateError('Seller analytics data could not be loaded.');
  }
}
