import '../models/seller_analytics.dart';
import '../services/seller_analytics_service.dart';

class SellerAnalyticsRepository {
  SellerAnalyticsRepository({SellerAnalyticsService? service})
    : _service = service ?? SellerAnalyticsService();

  final SellerAnalyticsService _service;

  Future<SellerAnalytics> getMyAnalytics() async {
    final data = await _service.getMyAnalytics();

    return SellerAnalytics.fromJson(data);
  }
}
