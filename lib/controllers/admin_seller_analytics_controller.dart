import '../models/admin_seller_analytics.dart';
import '../repositories/admin_seller_analytics_repository.dart';

class AdminSellerAnalyticsController {
  AdminSellerAnalyticsController({AdminSellerAnalyticsRepository? repository})
    : _repository = repository ?? AdminSellerAnalyticsRepository();

  final AdminSellerAnalyticsRepository _repository;

  Future<AdminSellerAnalytics> loadAnalytics() {
    return _repository.getAnalytics();
  }
}
