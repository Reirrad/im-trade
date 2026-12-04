import '../models/admin_seller_analytics.dart';
import '../services/admin_seller_analytics_service.dart';

class AdminSellerAnalyticsRepository {
  AdminSellerAnalyticsRepository({AdminSellerAnalyticsService? service})
    : _service = service ?? AdminSellerAnalyticsService();

  final AdminSellerAnalyticsService _service;

  Future<AdminSellerAnalytics> getAnalytics() async {
    final data = await _service.getAnalytics();

    return AdminSellerAnalytics.fromJson(data);
  }
}
