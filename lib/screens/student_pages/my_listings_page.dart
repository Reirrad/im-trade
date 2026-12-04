import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/models/marketplace_product.dart';
import 'package:im_trade/screens/student_pages/edit_listing_page.dart';
import 'package:im_trade/screens/student_pages/product_detail_page.dart';
import 'package:im_trade/services/product_service.dart';
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/theme/app_icon.dart';

class MyListingsPage extends StatefulWidget {
  const MyListingsPage({super.key});

  @override
  State<MyListingsPage> createState() => _MyListingsPageState();
}

class _MyListingsPageState extends State<MyListingsPage> {
  final ProductService _service = ProductService();
  List<MarketplaceProduct> _products = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final products = await _service.getMyProducts();
      if (mounted) setState(() => _products = products);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _changeStatus(MarketplaceProduct product, String status) async {
    try {
      await _service.updateStatus(product.id, status);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Listing marked as $status.')));
      }
      await _load();
    } catch (error) {
      if (mounted) _showError('Could not update listing: $error');
    }
  }

  Future<void> _delete(MarketplaceProduct product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete listing?'),
        content: Text('Delete "${product.title}" and its uploaded image?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _service.deleteProduct(product.id);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Listing deleted.')));
      }
      await _load();
    } catch (error) {
      if (mounted) _showError('Could not delete listing: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppTheme.danger),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? _EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Could not load listings',
                subtitle: _error!,
                action: TextButton(
                  onPressed: _load,
                  child: const Text('Retry'),
                ),
              )
            : _products.isEmpty
            ? const _EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'No listings yet',
                subtitle: 'Items you publish will appear here for management.',
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                itemCount: _products.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final product = _products[index];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailPage(product: product),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(11),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(
                                width: 72,
                                height: 72,
                                child: product.imageUrl?.isNotEmpty == true
                                    ? Image.network(
                                        product.imageUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) =>
                                            const _Placeholder(),
                                      )
                                    : const _Placeholder(),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    product.formattedPrice,
                                    style: const TextStyle(
                                      color: AppTheme.navy,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Row(
                                    children: [
                                      _StatusBadge(status: product.status),
                                      const SizedBox(width: 7),
                                      Flexible(
                                        child: Text(
                                          product.marketplaceType,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Listing actions',
                              onSelected: (value) {
                                if (value == 'Edit') {
                                  Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditListingPage(product: product),
                                    ),
                                  ).then((changed) {
                                    if (changed == true) _load();
                                  });
                                } else if (value == 'Available' ||
                                    value == 'Sold') {
                                  _changeStatus(product, value);
                                } else if (value == 'Delete') {
                                  _delete(product);
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'Edit',
                                  child: Text('Edit listing'),
                                ),
                                PopupMenuItem(
                                  value: 'Available',
                                  child: Text('Mark available'),
                                ),
                                PopupMenuItem(
                                  value: 'Sold',
                                  child: Text('Mark sold'),
                                ),
                                PopupMenuDivider(),
                                PopupMenuItem(
                                  value: 'Delete',
                                  child: Text('Delete listing'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final color = normalized == 'sold'
        ? AppTheme.success
        : normalized == 'reserved'
        ? AppTheme.warning
        : AppTheme.teal;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 120),
        Icon(icon, size: 44, color: AppTheme.textSecondary),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (action != null) ...[
          const SizedBox(height: 10),
          Center(child: action!),
        ],
      ],
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppTheme.surfaceMuted,
      child: Center(
        child: Icon(Icons.image_outlined, color: Color(0xFF98A2B3), size: 30),
      ),
    );
  }
}
