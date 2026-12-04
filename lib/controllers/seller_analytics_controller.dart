import '../models/seller_analytics.dart';
import '../repositories/seller_analytics_repository.dart';

class SellerAnalyticsController {
  SellerAnalyticsController({SellerAnalyticsRepository? repository})
    : _repository = repository ?? SellerAnalyticsRepository();

  final SellerAnalyticsRepository _repository;

  Future<SellerAnalytics> loadAnalytics() {
    return _repository.getMyAnalytics();
  }
}
