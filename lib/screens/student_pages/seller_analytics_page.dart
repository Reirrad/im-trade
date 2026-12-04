import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/controllers/seller_analytics_controller.dart';
import 'package:im_trade/models/seller_analytics.dart';
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/screens/student_pages/seller_orders_page.dart';
import 'package:im_trade/theme/app_icon.dart';

class SellerAnalyticsPage extends StatefulWidget {
  const SellerAnalyticsPage({super.key});

  @override
  State<SellerAnalyticsPage> createState() => _SellerAnalyticsPageState();
}

class _SellerAnalyticsPageState extends State<SellerAnalyticsPage> {
  final SellerAnalyticsController _controller = SellerAnalyticsController();
  late Future<SellerAnalytics> _analyticsFuture;

  @override
  void initState() {
    super.initState();
    _analyticsFuture = _controller.loadAnalytics();
  }

  Future<void> _refresh() async {
    setState(() => _analyticsFuture = _controller.loadAnalytics());
    await _analyticsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seller Analytics')),
      body: FutureBuilder<SellerAnalytics>(
        future: _analyticsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 100),
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 42,
                    color: AppTheme.danger,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Unable to load seller analytics',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: OutlinedButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Retry'),
                    ),
                  ),
                ],
              ),
            );
          }

          final analytics = snapshot.data!;
          final rate = (analytics.sellThroughRate / 100)
              .clamp(0.0, 1.0)
              .toDouble();

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  'Selling performance',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                const Text(
                  'A summary of listing engagement and seller-confirmed order activity on IM Trade.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 22),
                _MetricGrid(analytics: analytics),
                const SizedBox(height: 14),
                Card(
                  color: AppTheme.kpmMaroonDark,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 15, 10, 15),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order requests',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Review pending requests and confirm several at once.',
                                style: TextStyle(
                                  color: Color(0xFFEAD9DD),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SellerOrdersPage(),
                            ),
                          ),
                          icon: const Icon(Icons.receipt_long_outlined),
                          label: const Text('Manage'),
                          style: ButtonStyle(
                            backgroundColor: WidgetStatePropertyAll(
                              Color(0x26FFFFFF),
                            ),
                            foregroundColor: const WidgetStatePropertyAll(
                              Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Sell-through rate',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '${analytics.sellThroughRate.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: AppTheme.kpmMaroon,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Share of your listings currently marked as sold. This does not verify payment.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: rate,
                            minHeight: 8,
                            backgroundColor: AppTheme.surfaceMuted,
                            color: AppTheme.kpmBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Order confirmation rate',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '${analytics.orderConfirmationRate.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: AppTheme.kpmMaroon,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Confirmed orders divided by all order requests.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const _SectionTitle('Performance details'),
                const SizedBox(height: 9),
                Card(
                  child: Column(
                    children: [
                      _DetailRow(
                        icon: Icons.favorite_border_rounded,
                        title: 'Favorites received',
                        subtitle: 'Saves across all your listings',
                        value: '${analytics.totalFavorites}',
                      ),
                      const Divider(),
                      _DetailRow(
                        icon: Icons.visibility_outlined,
                        title: 'Listing views',
                        subtitle: 'Times buyers opened your listings',
                        value: '${analytics.listingViews}',
                      ),
                      const Divider(),
                      _DetailRow(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'WhatsApp contacts',
                        subtitle: 'Contact Seller button clicks',
                        value: '${analytics.whatsappContacts}',
                      ),
                      const Divider(),
                      _DetailRow(
                        icon: Icons.receipt_long_outlined,
                        title: 'Order requests',
                        subtitle: 'Buyer order requests created in IM Trade',
                        value: '${analytics.orderRequests}',
                      ),
                      const Divider(),
                      _DetailRow(
                        icon: Icons.check_circle_outline_rounded,
                        title: 'Confirmed orders',
                        subtitle: 'Orders confirmed by you',
                        value: '${analytics.confirmedOrders}',
                      ),
                      const Divider(),
                      _DetailRow(
                        icon: Icons.inventory_2_outlined,
                        title: 'Confirmed units',
                        subtitle: 'Total quantity from confirmed orders',
                        value: '${analytics.confirmedQuantity}',
                      ),
                      const Divider(),
                      _DetailRow(
                        icon: Icons.sell_outlined,
                        title: 'Average listing price',
                        subtitle: 'Average asking price across listings',
                        value:
                            'RM ${analytics.averageListingPrice.toStringAsFixed(2)}',
                      ),
                      const Divider(),
                      _DetailRow(
                        icon: Icons.receipt_long_outlined,
                        title: 'Sold listing value',
                        subtitle: 'Recorded value of listings marked as sold',
                        value:
                            'RM ${analytics.soldListingValue.toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Sold listing value is based on listing prices and is not confirmed transaction revenue.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.analytics});

  final SellerAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _MetricCard(
              width: width,
              label: 'Listings',
              value: analytics.totalListings,
              icon: Icons.inventory_2_outlined,
              color: AppTheme.kpmBlue,
            ),
            _MetricCard(
              width: width,
              label: 'Sold',
              value: analytics.soldListings,
              icon: Icons.check_circle_outline_rounded,
              color: AppTheme.success,
            ),
            _MetricCard(
              width: width,
              label: 'Available',
              value: analytics.availableListings,
              icon: Icons.storefront_outlined,
              color: AppTheme.kpmMaroon,
            ),
            _MetricCard(
              width: width,
              label: 'Reserved',
              value: analytics.reservedListings,
              icon: Icons.schedule_outlined,
              color: AppTheme.kpmBrown,
            ),
          ],
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final double width;
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, color: color, size: 19),
              ),
              const SizedBox(height: 14),
              Text(
                '$value',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.titleMedium);
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 21, color: AppTheme.navy),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
