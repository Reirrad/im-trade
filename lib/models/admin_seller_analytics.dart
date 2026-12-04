class AdminSellerAnalytics {
  const AdminSellerAnalytics({
    required this.summary,
    required this.sellers,
    required this.categories,
  });

  final AdminAnalyticsSummary summary;
  final List<AdminSellerPerformance> sellers;
  final List<AdminCategoryPerformance> categories;

  factory AdminSellerAnalytics.fromJson(Map<String, dynamic> json) {
    final sellerData = (json['sellers'] as List<dynamic>? ?? []);

    final categoryData = (json['categories'] as List<dynamic>? ?? []);

    return AdminSellerAnalytics(
      summary: AdminAnalyticsSummary.fromJson(
        Map<String, dynamic>.from(json['summary'] as Map? ?? {}),
      ),
      sellers: sellerData
          .map(
            (e) => AdminSellerPerformance.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      categories: categoryData
          .map(
            (e) => AdminCategoryPerformance.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
    );
  }
}

class AdminAnalyticsSummary {
  const AdminAnalyticsSummary({
    required this.approvedStudents,
    required this.activeSellers,
    required this.totalListings,
    required this.availableListings,
    required this.reservedListings,
    required this.soldListings,
    required this.totalFavorites,
    required this.listingViews,
    required this.whatsappContacts,
    required this.orderRequests,
    required this.confirmedOrders,
    required this.confirmedQuantity,
    required this.overallSellThroughRate,
    required this.soldListingValue,
  });

  final int approvedStudents;
  final int activeSellers;
  final int totalListings;
  final int availableListings;
  final int reservedListings;
  final int soldListings;
  final int totalFavorites;
  final int listingViews;
  final int whatsappContacts;
  final int orderRequests;
  final int confirmedOrders;
  final int confirmedQuantity;

  final double overallSellThroughRate;
  final double soldListingValue;

  factory AdminAnalyticsSummary.fromJson(Map<String, dynamic> json) {
    return AdminAnalyticsSummary(
      approvedStudents: _toInt(json['approved_students']),
      activeSellers: _toInt(json['active_sellers']),
      totalListings: _toInt(json['total_listings']),
      availableListings: _toInt(json['available_listings']),
      reservedListings: _toInt(json['reserved_listings']),
      soldListings: _toInt(json['sold_listings']),
      totalFavorites: _toInt(json['total_favorites']),
      listingViews: _toInt(json['listing_views']),
      whatsappContacts: _toInt(json['whatsapp_contacts']),
      orderRequests: _toInt(json['order_requests']),
      confirmedOrders: _toInt(json['confirmed_orders']),
      confirmedQuantity: _toInt(json['confirmed_quantity']),
      overallSellThroughRate: _toDouble(json['overall_sell_through_rate']),
      soldListingValue: _toDouble(json['sold_listing_value']),
    );
  }
}

class AdminSellerPerformance {
  const AdminSellerPerformance({
    required this.sellerId,
    required this.fullName,
    required this.username,
    required this.email,
    required this.totalListings,
    required this.availableListings,
    required this.reservedListings,
    required this.soldListings,
    required this.totalFavorites,
    required this.listingViews,
    required this.whatsappContacts,
    required this.orderRequests,
    required this.confirmedOrders,
    required this.confirmedQuantity,
    required this.sellThroughRate,
    required this.soldListingValue,
  });

  final String sellerId;
  final String fullName;
  final String username;
  final String email;

  final int totalListings;
  final int availableListings;
  final int reservedListings;
  final int soldListings;
  final int totalFavorites;
  final int listingViews;
  final int whatsappContacts;
  final int orderRequests;
  final int confirmedOrders;
  final int confirmedQuantity;

  final double sellThroughRate;
  final double soldListingValue;

  factory AdminSellerPerformance.fromJson(Map<String, dynamic> json) {
    return AdminSellerPerformance(
      sellerId: json['seller_id']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      totalListings: _toInt(json['total_listings']),
      availableListings: _toInt(json['available_listings']),
      reservedListings: _toInt(json['reserved_listings']),
      soldListings: _toInt(json['sold_listings']),
      totalFavorites: _toInt(json['total_favorites']),
      listingViews: _toInt(json['listing_views']),
      whatsappContacts: _toInt(json['whatsapp_contacts']),
      orderRequests: _toInt(json['order_requests']),
      confirmedOrders: _toInt(json['confirmed_orders']),
      confirmedQuantity: _toInt(json['confirmed_quantity']),
      sellThroughRate: _toDouble(json['sell_through_rate']),
      soldListingValue: _toDouble(json['sold_listing_value']),
    );
  }
}

class AdminCategoryPerformance {
  const AdminCategoryPerformance({
    required this.categoryId,
    required this.name,
    required this.totalListings,
    required this.soldListings,
    required this.availableListings,
  });

  final int categoryId;
  final String name;

  final int totalListings;
  final int soldListings;
  final int availableListings;

  factory AdminCategoryPerformance.fromJson(Map<String, dynamic> json) {
    return AdminCategoryPerformance(
      categoryId: _toInt(json['category_id']),
      name: json['name']?.toString() ?? '',
      totalListings: _toInt(json['total_listings']),
      soldListings: _toInt(json['sold_listings']),
      availableListings: _toInt(json['available_listings']),
    );
  }
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();

  return int.tryParse(value.toString()) ?? 0;
}

double _toDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();

  return double.tryParse(value.toString()) ?? 0;
}
