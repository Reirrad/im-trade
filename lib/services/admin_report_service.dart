import 'package:im_trade/models/marketplace_product.dart';
import 'package:im_trade/services/product_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminReport {
  const AdminReport({
    required this.id,
    required this.productId,
    required this.reason,
    required this.description,
    required this.createdAt,
    required this.reporterName,
    required this.product,
  });

  final String id;
  final String productId;
  final String reason;
  final String? description;
  final DateTime createdAt;
  final String reporterName;
  final MarketplaceProduct product;
}

class AdminReportService {
  AdminReportService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  final ProductService _productService = ProductService();

  static const _productSelect =
      'id, seller_id, category_id, title, description, price, quantity, '
      'condition, meeting_location, pickup_method, status, created_at, '
      'marketplace_type, seller_display_name, categories(name), '
      'profiles!products_seller_id_fkey(full_name, phone_number), '
      'product_images(image_url)';

  Future<List<AdminReport>> loadReports() async {
    final rows = await _client
        .from('product_reports')
        .select('id, product_id, reporter_id, reason, description, created_at')
        .order('created_at', ascending: false);

    final rawReports = (rows as List)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();

    if (rawReports.isEmpty) return const [];

    final productIds = rawReports
        .map((row) => row['product_id']?.toString())
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    final reporterIds = rawReports
        .map((row) => row['reporter_id']?.toString())
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();

    final products = await _productService.getProductsByIds(productIds);
    final productById = {for (final product in products) product.id: product};

    final reporterNames = <String, String>{};
    if (reporterIds.isNotEmpty) {
      final profileRows = await _client
          .from('profiles')
          .select('id, full_name')
          .inFilter('id', reporterIds);
      for (final raw in (profileRows as List)) {
        final row = Map<String, dynamic>.from(raw as Map);
        reporterNames[row['id'].toString()] =
            row['full_name']?.toString().trim().isNotEmpty == true
                ? row['full_name'].toString()
                : 'Unknown student';
      }
    }

    final reports = <AdminReport>[];
    for (final row in rawReports) {
      final productId = row['product_id']?.toString();
      final product = productId == null ? null : productById[productId];
      if (product == null) continue;

      final reporterId = row['reporter_id']?.toString() ?? '';
      reports.add(
        AdminReport(
          id: row['id'].toString(),
          productId: product.id,
          reason: row['reason']?.toString() ?? 'Other',
          description: row['description']?.toString(),
          createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ??
              DateTime.now(),
          reporterName: reporterNames[reporterId] ?? 'Unknown student',
          product: product,
        ),
      );
    }
    return reports;
  }

  Future<void> deleteReportedListing(String productId) async {
    final user = _client.auth.currentUser;
    if (user == null) throw StateError('Please sign in first.');

    // Remove product images from Storage before deleting the database row.
    final imageRows = await _client
        .from('product_images')
        .select('image_url')
        .eq('product_id', productId);

    final paths = (imageRows as List)
        .map((row) => _storagePathFromPublicUrl(row['image_url']?.toString()))
        .whereType<String>()
        .toList();

    if (paths.isNotEmpty) {
      await _client.storage.from(ProductService.productImagesBucket).remove(paths);
    }

    await _client.rpc('admin_delete_product', params: {
      'target_product_id': productId,
    });
  }

  String? _storagePathFromPublicUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    const bucket = ProductService.productImagesBucket;
    final marker = '/storage/v1/object/public/$bucket/';
    final index = url.indexOf(marker);
    if (index < 0) return null;
    return Uri.decodeComponent(url.substring(index + marker.length));
  }
}
