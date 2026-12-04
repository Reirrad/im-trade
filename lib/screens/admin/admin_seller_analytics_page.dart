import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/controllers/admin_seller_analytics_controller.dart';
import 'package:im_trade/models/admin_seller_analytics.dart';
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/theme/app_icon.dart';

class AdminSellerAnalyticsPage extends StatefulWidget {
  const AdminSellerAnalyticsPage({super.key});

  @override
  State<AdminSellerAnalyticsPage> createState() =>
      _AdminSellerAnalyticsPageState();
}

class _AdminSellerAnalyticsPageState extends State<AdminSellerAnalyticsPage> {
  final _controller = AdminSellerAnalyticsController();
  late Future<AdminSellerAnalytics> _future;

  @override
  void initState() {
    super.initState();
    _future = _controller.loadAnalytics();
  }

  Future<void> _refresh() async {
    setState(() => _future = _controller.loadAnalytics());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seller Analytics')),
      body: FutureBuilder<AdminSellerAnalytics>(
        future: _future,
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
                    'Unable to load marketplace analytics',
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

          final data = snapshot.data!;
          final summary = data.summary;
          final rate = (summary.overallSellThroughRate / 100)
              .clamp(0.0, 1.0)
              .toDouble();

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(
                  'Marketplace performance',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                const Text(
                  'System-wide seller activity and listing performance.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 22),
                _SummaryGrid(summary: summary),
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
                                'Overall sell-through rate',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              '${summary.overallSellThroughRate.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: AppTheme.navy,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Percentage of all marketplace listings currently marked as sold.',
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
                            color: AppTheme.teal,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(
                              Icons.receipt_long_outlined,
                              size: 20,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 9),
                            const Expanded(
                              child: Text(
                                'Sold listing value',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            Text(
                              'RM ${summary.soldListingValue.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _SectionHeading(
                  title: 'Top sellers',
                  subtitle: data.sellers.isEmpty
                      ? 'No seller activity yet.'
                      : 'Ranked by sold listings and overall listing activity.',
                ),
                const SizedBox(height: 10),
                if (data.sellers.isEmpty)
                  const _EmptyCard(
                    icon: Icons.people_outline_rounded,
                    text: 'No seller activity yet.',
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (final entry
                            in data.sellers
                                .take(10)
                                .toList()
                                .asMap()
                                .entries) ...[
                          _SellerRow(rank: entry.key + 1, seller: entry.value),
                          if (entry.key < data.sellers.take(10).length - 1)
                            const Divider(),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                _SectionHeading(
                  title: 'Category activity',
                  subtitle: data.categories.isEmpty
                      ? 'No category activity yet.'
                      : 'Categories ordered by listing activity.',
                ),
                const SizedBox(height: 10),
                if (data.categories.isEmpty)
                  const _EmptyCard(
                    icon: Icons.category_outlined,
                    text: 'No category activity yet.',
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (final entry
                            in data.categories.asMap().entries) ...[
                          _CategoryRow(category: entry.value),
                          if (entry.key < data.categories.length - 1)
                            const Divider(),
                        ],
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

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({required this.summary});

  final AdminAnalyticsSummary summary;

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
              label: 'Active sellers',
              value: '${summary.activeSellers}',
              icon: Icons.people_outline_rounded,
              color: AppTheme.teal,
            ),
            _MetricCard(
              width: width,
              label: 'Total listings',
              value: '${summary.totalListings}',
              icon: Icons.inventory_2_outlined,
              color: AppTheme.navy,
            ),
            _MetricCard(
              width: width,
              label: 'Sold listings',
              value: '${summary.soldListings}',
              icon: Icons.check_circle_outline_rounded,
              color: AppTheme.success,
            ),
            _MetricCard(
              width: width,
              label: 'Favorites',
              value: '${summary.totalFavorites}',
              icon: Icons.favorite_border_rounded,
              color: AppTheme.kpmRed,
            ),
            _MetricCard(
              width: width,
              label: 'WhatsApp contacts',
              value: '${summary.whatsappContacts}',
              icon: Icons.chat_bubble_outline_rounded,
              color: AppTheme.kpmBrown,
            ),
            _MetricCard(
              width: width,
              label: 'Order requests',
              value: '${summary.orderRequests}',
              icon: Icons.receipt_long_outlined,
              color: AppTheme.kpmBlue,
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
  final String value;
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
                value,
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 3),
        Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SellerRow extends StatelessWidget {
  const _SellerRow({required this.rank, required this.seller});

  final int rank;
  final AdminSellerPerformance seller;

  @override
  Widget build(BuildContext context) {
    final name = seller.fullName.trim().isEmpty
        ? seller.username
        : seller.fullName;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              rank.toString().padLeft(2, '0'),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${seller.confirmedOrders} confirmed · ${seller.confirmedQuantity} units · ${seller.whatsappContacts} contacts',
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${seller.sellThroughRate.toStringAsFixed(1)}%',
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category});

  final AdminCategoryPerformance category;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          const Icon(
            Icons.category_outlined,
            color: AppTheme.textSecondary,
            size: 20,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  '${category.totalListings} listings · ${category.availableListings} available',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${category.soldListings} sold',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.textSecondary),
            const SizedBox(width: 12),
            Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
