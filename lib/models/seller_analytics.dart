class SellerAnalytics {
  const SellerAnalytics({
    required this.totalListings,
    required this.availableListings,
    required this.reservedListings,
    required this.soldListings,
    required this.totalFavorites,
    required this.listingViews,
    required this.whatsappContacts,
    required this.orderRequests,
    required this.confirmedOrders,
    required this.rejectedOrders,
    required this.confirmedQuantity,
    required this.sellThroughRate,
    required this.orderConfirmationRate,
    required this.averageListingPrice,
    required this.soldListingValue,
  });

  final int totalListings;
  final int availableListings;
  final int reservedListings;
  final int soldListings;
  final int totalFavorites;
  final int listingViews;
  final int whatsappContacts;
  final int orderRequests;
  final int confirmedOrders;
  final int rejectedOrders;
  final int confirmedQuantity;

  final double sellThroughRate;
  final double orderConfirmationRate;
  final double averageListingPrice;
  final double soldListingValue;

  factory SellerAnalytics.fromJson(Map<String, dynamic> json) {
    return SellerAnalytics(
      totalListings: _toInt(json['total_listings']),
      availableListings: _toInt(json['available_listings']),
      reservedListings: _toInt(json['reserved_listings']),
      soldListings: _toInt(json['sold_listings']),
      totalFavorites: _toInt(json['total_favorites']),
      listingViews: _toInt(json['listing_views']),
      whatsappContacts: _toInt(json['whatsapp_contacts']),
      orderRequests: _toInt(json['order_requests']),
      confirmedOrders: _toInt(json['confirmed_orders']),
      rejectedOrders: _toInt(json['rejected_orders']),
      confirmedQuantity: _toInt(json['confirmed_quantity']),
      sellThroughRate: _toDouble(json['sell_through_rate']),
      orderConfirmationRate: _toDouble(json['order_confirmation_rate']),
      averageListingPrice: _toDouble(json['average_listing_price']),
      soldListingValue: _toDouble(json['sold_listing_value']),
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}
