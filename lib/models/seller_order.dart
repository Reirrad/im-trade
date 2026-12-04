class SellerOrder {
  const SellerOrder({
    required this.id,
    required this.productId,
    required this.productTitle,
    required this.buyerName,
    required this.quantity,
    required this.unitPrice,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String productId;
  final String productTitle;
  final String buyerName;
  final int quantity;
  final double unitPrice;
  final String status;
  final DateTime createdAt;

  double get totalValue => quantity * unitPrice;

  factory SellerOrder.fromMap(Map<String, dynamic> map) {
    final product = map['product'] is Map
        ? Map<String, dynamic>.from(map['product'] as Map)
        : const <String, dynamic>{};
    final buyer = map['buyer'] is Map
        ? Map<String, dynamic>.from(map['buyer'] as Map)
        : const <String, dynamic>{};

    return SellerOrder(
      id: map['id']?.toString() ?? '',
      productId: map['product_id']?.toString() ?? '',
      productTitle: product['title']?.toString() ?? 'Listing',
      buyerName: buyer['full_name']?.toString() ?? 'Buyer',
      quantity: _toInt(map['quantity']),
      unitPrice: _toDouble(product['price']),
      status: map['status']?.toString() ?? 'pending',
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
