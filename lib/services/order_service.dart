import 'package:im_trade/models/seller_order.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderService {
  OrderService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String? get currentUserId => _client.auth.currentUser?.id;

  Future<String> createOrderRequest({
    required String productId,
    required int quantity,
  }) async {
    final result = await _client.rpc(
      'create_order_request',
      params: {
        'p_product_id': productId,
        'p_quantity': quantity,
      },
    );
    return result.toString();
  }

  Future<List<SellerOrder>> getMySellerOrders({String? status}) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Please sign in first.');

    // Apply all filters before calling order(). In PostgREST 2.x, order()
    // changes the builder type to PostgrestTransformBuilder, which does not
    // expose filter methods such as eq().
    final baseQuery = _client
        .from('orders')
        .select(
          'id, product_id, quantity, status, created_at, '
          'product:products(title, price), buyer:profiles!orders_buyer_id_fkey(full_name)',
        )
        .eq('seller_id', user.id);

    final filteredQuery = (status != null && status.isNotEmpty)
        ? baseQuery.eq('status', status)
        : baseQuery;

    final rows = await filteredQuery.order('created_at', ascending: false);
    return (rows as List)
        .map((row) => SellerOrder.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  Future<void> confirmOrder(String orderId) async {
    await _client.rpc(
      'confirm_order',
      params: {'p_order_id': orderId},
    );
  }

  Future<Map<String, dynamic>> confirmOrders(List<String> orderIds) async {
    final response = await _client.rpc(
      'confirm_orders',
      params: {'p_order_ids': orderIds},
    );
    if (response is Map) return Map<String, dynamic>.from(response);
    return {'confirmed': 0, 'rejected': 0};
  }

  Future<void> rejectOrder(String orderId) async {
    await _client.rpc(
      'reject_order',
      params: {'p_order_id': orderId},
    );
  }
}
