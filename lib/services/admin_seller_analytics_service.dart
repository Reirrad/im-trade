import 'package:supabase_flutter/supabase_flutter.dart';

class AdminSellerAnalyticsService {
  AdminSellerAnalyticsService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<Map<String, dynamic>> getAnalytics() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw StateError('Administrator must be signed in.');
    }

    final response = await _client.rpc('get_admin_seller_analytics');

    if (response is Map) {
      return Map<String, dynamic>.from(response);
    }

    throw StateError('Admin analytics data could not be loaded.');
  }
}
