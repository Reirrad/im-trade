import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/controllers/favorite_controller.dart';
import 'package:im_trade/models/marketplace_product.dart';
import 'package:im_trade/screens/student_pages/product_detail_page.dart';
import 'package:im_trade/services/product_service.dart';
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/widgets/favorite_button.dart';
import 'package:im_trade/theme/app_icon.dart';

class MarketplaceListingPage extends StatefulWidget {
  const MarketplaceListingPage({
    super.key,
    required this.title,
    required this.marketplaceType,
  });

  final String title;
  final String marketplaceType;

  @override
  State<MarketplaceListingPage> createState() => _MarketplaceListingPageState();
}

class _MarketplaceListingPageState extends State<MarketplaceListingPage> {
  final ProductService _productService = ProductService();
  final FavoriteController _favoriteController = FavoriteController();
  final TextEditingController _searchController = TextEditingController();

  List<MarketplaceProduct> _products = const [];
  Set<String> _favoriteIds = <String>{};
  final Set<String> _favoriteLoadingIds = <String>{};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        _productService.getProductsByMarketplace(widget.marketplaceType),
        _favoriteController.loadIds(),
      ]);
      if (!mounted) return;
      setState(() {
        _products = results[0] as List<MarketplaceProduct>;
        _favoriteIds = results[1] as Set<String>;
      });
    } catch (error, stackTrace) {
      debugPrint('Failed to load ${widget.marketplaceType}: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refreshFavorites() async {
    try {
      final ids = await _favoriteController.loadIds();
      if (mounted) setState(() => _favoriteIds = ids);
    } catch (_) {
      // Keep the current hearts when the refresh fails.
    }
  }

  Future<void> _toggleFavorite(MarketplaceProduct product) async {
    if (_favoriteLoadingIds.contains(product.id)) return;

    final wasSaved = _favoriteIds.contains(product.id);
    setState(() {
      _favoriteLoadingIds.add(product.id);
      if (wasSaved) {
        _favoriteIds.remove(product.id);
      } else {
        _favoriteIds.add(product.id);
      }
    });

    try {
      await _favoriteController.toggle(
        productId: product.id,
        currentlySaved: wasSaved,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        if (wasSaved) {
          _favoriteIds.add(product.id);
        } else {
          _favoriteIds.remove(product.id);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update saved listing: $error'),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) setState(() => _favoriteLoadingIds.remove(product.id));
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final visibleProducts = query.isEmpty
        ? _products
        : _products.where((product) {
            return product.title.toLowerCase().contains(query) ||
                product.sellerDisplayName.toLowerCase().contains(query) ||
                (product.categoryName?.toLowerCase().contains(query) ?? false);
          }).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'IM Trade',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '${widget.title} marketplace',
              style: const TextStyle(
                color: Color(0xFFEAD9DD),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search ${widget.title} listings',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    width: 0.6,
                    color: const Color(0xFFF5C6C2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppTheme.danger,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Listings could not be loaded.',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    TextButton(
                      onPressed: _loadProducts,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadProducts,
              child: visibleProducts.isEmpty && !_loading
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(24),
                      children: [
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.48,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceMuted,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: const Icon(
                                    Icons.inventory_2_outlined,
                                    size: 28,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  query.isEmpty
                                      ? 'No ${widget.title} listings yet'
                                      : 'No matching listings',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  query.isEmpty
                                      ? 'New listings posted here will appear automatically.'
                                      : 'Try another product, seller or category name.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth >= 900
                            ? 4
                            : constraints.maxWidth >= 620
                            ? 3
                            : 2;

                        return GridView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                mainAxisExtent: 248,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                          itemCount: visibleProducts.length,
                          itemBuilder: (context, index) {
                            final product = visibleProducts[index];
                            return _ProductCard(
                              product: product,
                              isFavorite: _favoriteIds.contains(product.id),
                              favoriteLoading: _favoriteLoadingIds.contains(
                                product.id,
                              ),
                              onFavorite: () => _toggleFavorite(product),
                              onChanged: _loadProducts,
                              onReturned: _refreshFavorites,
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.isFavorite,
    required this.favoriteLoading,
    required this.onFavorite,
    required this.onChanged,
    required this.onReturned,
  });

  final MarketplaceProduct product;
  final bool isFavorite;
  final bool favoriteLoading;
  final VoidCallback onFavorite;
  final Future<void> Function() onChanged;
  final Future<void> Function() onReturned;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          final changed = await Navigator.push<bool>(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailPage(product: product),
            ),
          );
          if (changed == true) {
            await onChanged();
          } else {
            await onReturned();
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 142,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ProductImage(product: product),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: FavoriteButton(
                      isSaved: isFavorite,
                      isLoading: favoriteLoading,
                      onPressed: onFavorite,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        height: 1.25,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Text(
                      product.formattedPrice,
                      style: const TextStyle(
                        color: AppTheme.teal,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 14,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            product.sellerDisplayName,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.product});

  final MarketplaceProduct product;

  @override
  Widget build(BuildContext context) {
    if (product.imageUrl?.isNotEmpty == true) {
      return Image.network(
        product.imageUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _ImagePlaceholder(),
      );
    }
    return const _ImagePlaceholder();
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppTheme.surfaceMuted,
      child: Center(
        child: Icon(Icons.image_outlined, size: 38, color: Color(0xFF98A2B3)),
      ),
    );
  }
}
