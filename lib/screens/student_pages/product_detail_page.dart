import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/models/marketplace_product.dart';
import 'package:im_trade/services/favorite_service.dart';
import 'package:im_trade/services/report_service.dart';
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/services/external_app_service.dart';
import 'package:im_trade/services/marketplace_activity_service.dart';
import 'package:im_trade/services/order_service.dart';
import 'package:im_trade/theme/app_icon.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.product});

  final MarketplaceProduct product;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final FavoriteService _favoriteService = FavoriteService();
  final ReportService _reportService = ReportService();
  final MarketplaceActivityService _activityService =
      MarketplaceActivityService();
  final OrderService _orderService = OrderService();
  int _selectedQuantity = 1;
  bool _orderLoading = false;
  bool _favorite = false;
  bool _favoriteLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.product.isDatabaseProduct) {
      _loadFavorite();
      _activityService.recordProductView(widget.product.id);
    }
  }

  Future<void> _loadFavorite() async {
    try {
      final value = await _favoriteService.isFavorite(widget.product.id);
      if (mounted) setState(() => _favorite = value);
    } catch (_) {
      // Detail page remains usable when favorites are unavailable.
    }
  }

  Future<void> _toggleFavorite() async {
    if (!widget.product.isDatabaseProduct || _favoriteLoading) return;
    setState(() => _favoriteLoading = true);
    final next = !_favorite;
    try {
      await _favoriteService.setFavorite(widget.product.id, next);
      if (mounted) setState(() => _favorite = next);
    } catch (error) {
      if (mounted) _showMessage('Could not update saved item: $error', true);
    } finally {
      if (mounted) setState(() => _favoriteLoading = false);
    }
  }

  Future<void> _contactSeller({bool createOrder = false}) async {
    final phone = widget.product.sellerPhone?.trim();
    if (phone == null || phone.isEmpty) {
      _showMessage('The seller has not added a phone number yet.', true);
      return;
    }

    if (ExternalAppService.normalizeMalaysianPhone(phone) == null) {
      _showMessage('The seller phone number is not valid.', true);
      return;
    }

    if (_orderLoading) return;
    setState(() => _orderLoading = true);

    try {
      String? orderId;
      if (createOrder) {
        final quantity = _selectedQuantity
            .clamp(1, widget.product.quantity)
            .toInt();
        orderId = await _orderService.createOrderRequest(
          productId: widget.product.id,
          quantity: quantity,
        );
      }

      await _activityService.recordWhatsAppContact(widget.product.id);

      final orderText = orderId == null
          ? ''
          : ' I would like to order $_selectedQuantity ${widget.product.title} '
                '(${widget.product.formattedPrice} each). Order reference: $orderId.';
      final message = createOrder
          ? 'Hi, I am contacting you about ${widget.product.title} on IM Trade.$orderText'
          : 'Hi, I am interested in ${widget.product.title} (${widget.product.formattedPrice}) on IM Trade.';

      final opened = await ExternalAppService.openWhatsApp(
        phoneNumber: phone,
        message: message,
      );

      if (!opened && mounted) {
        final normalized =
            ExternalAppService.normalizeMalaysianPhone(phone) ?? phone;
        await ExternalAppService.copyText('WhatsApp: +$normalized\n\n$message');
        if (!mounted) return;
        _showMessage(
          createOrder
              ? 'Order request saved. WhatsApp is unavailable, so the seller number and message were copied instead.'
              : 'WhatsApp is unavailable, so the seller number and message were copied instead.',
        );
      } else if (mounted) {
        _showMessage(
          createOrder
              ? 'Order request created. Continue the order conversation with the seller on WhatsApp.'
              : 'WhatsApp opened. You can discuss the item with the seller.',
        );
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          createOrder
              ? 'Could not create order request: $error'
              : 'Could not contact seller: $error',
          true,
        );
      }
    } finally {
      if (mounted) setState(() => _orderLoading = false);
    }
  }

  Future<void> _reportProduct() async {
    if (!widget.product.isDatabaseProduct) {
      _showMessage('This listing cannot be reported.', true);
      return;
    }

    final controller = TextEditingController();
    String reason = 'Misleading information';
    final submit = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Report listing'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: reason,
                items:
                    const [
                          'Misleading information',
                          'Prohibited item',
                          'Spam or duplicate',
                          'Suspicious seller',
                          'Other',
                        ]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  if (value != null) setDialogState(() => reason = value);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Additional details (optional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );

    if (submit != true) {
      controller.dispose();
      return;
    }

    try {
      await _reportService.submit(
        productId: widget.product.id,
        reason: reason,
        description: controller.text,
      );
      if (mounted) _showMessage('Report submitted.');
    } catch (error) {
      if (mounted) _showMessage('Could not submit report: $error', true);
    } finally {
      controller.dispose();
    }
  }

  void _showMessage(String message, [bool error = false]) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? AppTheme.danger : null,
        ),
      );
  }

  bool get _isOwnListing {
    final userId = _orderService.currentUserId;
    return userId != null &&
        userId.isNotEmpty &&
        widget.product.sellerId.trim().toLowerCase() ==
            userId.trim().toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listing details'),
        actions: [
          if (product.isDatabaseProduct)
            IconButton(
              onPressed: _favoriteLoading ? null : _toggleFavorite,
              icon: _favoriteLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      _favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: _favorite ? AppTheme.danger : null,
                    ),
              tooltip: _favorite ? 'Remove from saved' : 'Save item',
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'report') _reportProduct();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'report', child: Text('Report listing')),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(aspectRatio: 1.55, child: _buildProductImage(product)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.formattedPrice,
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      _chip(product.marketplaceType),
                      if (product.categoryName?.isNotEmpty == true)
                        _chip(product.categoryName!),
                      _chip(product.status),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Card(
                    child: Column(
                      children: [
                        _infoRow(
                          Icons.person_outline_rounded,
                          'Seller',
                          product.sellerDisplayName,
                        ),
                        const Divider(),
                        _infoRow(
                          Icons.inventory_2_outlined,
                          'Quantity',
                          product.quantity.toString(),
                        ),
                        const Divider(),
                        _infoRow(
                          Icons.verified_outlined,
                          'Condition',
                          product.condition,
                        ),
                        const Divider(),
                        _infoRow(
                          Icons.local_shipping_outlined,
                          'Pickup',
                          product.pickupMethod,
                        ),
                        if (product.meetingLocation?.isNotEmpty == true) ...[
                          const Divider(),
                          _infoRow(
                            Icons.location_on_outlined,
                            'Meeting location',
                            product.meetingLocation!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description.trim().isEmpty
                        ? 'No description provided.'
                        : product.description,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 26),
                  if (_isOwnListing) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.brownSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.kpmMaroon.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppTheme.kpmMaroon.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.storefront_rounded,
                              color: AppTheme.kpmMaroon,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'This is your listing',
                                  style: TextStyle(
                                    color: AppTheme.kpmMaroon,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Order requests and buyer contact actions are available to other students only.',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12.5,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else if (product.status.toLowerCase() == 'available') ...[
                    Card(
                      color: AppTheme.brownSoft,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order quantity',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Use a quantity when you want to create an order request.',
                                    style: TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: _orderLoading || _selectedQuantity <= 1
                                  ? null
                                  : () => setState(() => _selectedQuantity--),
                              icon: const Icon(
                                Icons.remove_circle_outline_rounded,
                              ),
                              color: AppTheme.kpmMaroon,
                            ),
                            Text(
                              '$_selectedQuantity',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.kpmMaroon,
                              ),
                            ),
                            IconButton(
                              onPressed:
                                  _orderLoading ||
                                      _selectedQuantity >= product.quantity
                                  ? null
                                  : () => setState(() => _selectedQuantity++),
                              icon: const Icon(
                                Icons.add_circle_outline_rounded,
                              ),
                              color: AppTheme.kpmMaroon,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _orderLoading
                            ? null
                            : () => _contactSeller(),
                        icon: const FaIcon(
                          FontAwesomeIcons.whatsapp,
                          size: 19,
                          color: Color(0xFF25D366),
                        ),
                        label: const Text('Contact seller on WhatsApp'),
                      ),
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _orderLoading
                            ? null
                            : () => _contactSeller(createOrder: true),
                        icon: _orderLoading
                            ? const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.receipt_long_outlined),
                        label: Text(
                          _orderLoading
                              ? 'Processing...'
                              : 'Request order & open WhatsApp',
                        ),
                      ),
                    ),
                  ] else ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _orderLoading
                            ? null
                            : () => _contactSeller(),
                        icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 19),
                        label: const Text('Contact seller on WhatsApp'),
                      ),
                    ),
                    const SizedBox(height: 9),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.redSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          width: 0.6,
                          color: AppTheme.danger.withValues(alpha: 0.20),
                        ),
                      ),
                      child: const Text(
                        'This listing is not currently available for new order requests.',
                        style: TextStyle(
                          color: AppTheme.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  const Text(
                    'IM Trade records the order request and seller confirmation status. Payment and the WhatsApp conversation remain outside IM Trade.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(width: 0.6, color: AppTheme.border),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 11),
          SizedBox(
            width: 94,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(MarketplaceProduct product) {
    if (product.imageUrl?.isNotEmpty == true) {
      return Image.network(
        product.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _imagePlaceholder(),
      );
    }
    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return const ColoredBox(
      color: AppTheme.surfaceMuted,
      child: Center(
        child: Icon(Icons.image_outlined, size: 58, color: Color(0xFF98A2B3)),
      ),
    );
  }
}
