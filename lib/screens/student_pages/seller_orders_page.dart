import 'package:material_ui/material_ui.dart' hide Icon;
import 'package:im_trade/models/seller_order.dart';
import 'package:im_trade/services/order_service.dart';
import 'package:im_trade/theme/app_theme.dart';
import 'package:im_trade/theme/app_icon.dart';

class SellerOrdersPage extends StatefulWidget {
  const SellerOrdersPage({super.key});

  @override
  State<SellerOrdersPage> createState() => _SellerOrdersPageState();
}

class _SellerOrdersPageState extends State<SellerOrdersPage> {
  final _service = OrderService();
  List<SellerOrder> _orders = const [];
  final Set<String> _selected = <String>{};
  bool _loading = true;
  bool _busy = false;
  String? _error;

  List<SellerOrder> get _pending =>
      _orders.where((order) => order.status == 'pending').toList();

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
      final orders = await _service.getMySellerOrders();
      if (!mounted) return;
      setState(() {
        _orders = orders;
        _selected.removeWhere((id) => !orders.any((order) => order.id == id));
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmSelected() async {
    if (_selected.isEmpty || _busy) return;
    setState(() => _busy = true);
    try {
      final result = await _service.confirmOrders(_selected.toList());
      if (!mounted) return;
      final confirmed = result['confirmed']?.toString() ?? '0';
      final rejected = result['rejected']?.toString() ?? '0';
      _selected.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$confirmed order(s) confirmed${rejected == '0' ? '.' : ', $rejected could not be confirmed.'}',
          ),
        ),
      );
      await _load();
    } catch (error) {
      if (mounted) _showError('Could not confirm orders: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject(SellerOrder order) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _service.rejectOrder(order.id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Order rejected.')));
      await _load();
    } catch (error) {
      if (mounted) _showError('Could not reject order: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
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
      appBar: AppBar(
        title: const Text('Seller Orders'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading || _busy ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? _ErrorState(message: _error!, retry: _load)
            : _buildOrders(),
      ),
      bottomNavigationBar: _pending.isNotEmpty
          ? SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: FilledButton.icon(
                onPressed: _selected.isEmpty || _busy ? null : _confirmSelected,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(
                  _selected.isEmpty
                      ? 'Select orders to confirm'
                      : 'Confirm ${_selected.length} selected',
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildOrders() {
    if (_orders.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 120),
          Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: AppTheme.textSecondary,
          ),
          SizedBox(height: 14),
          Center(child: Text('No order requests yet')),
          SizedBox(height: 5),
          Center(
            child: Text(
              'Buyer requests will appear here.',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (_pending.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_pending.length} Pending Order${_pending.length == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    if (_selected.length == _pending.length) {
                      _selected.clear();
                    } else {
                      _selected
                        ..clear()
                        ..addAll(_pending.map((order) => order.id));
                    }
                  });
                },
                child: Text(
                  _selected.length == _pending.length
                      ? 'Clear all'
                      : 'Select all',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        for (final order in _orders)
          _OrderCard(
            order: order,
            selected: _selected.contains(order.id),
            canSelect: order.status == 'pending',
            onSelected: order.status == 'pending'
                ? () => setState(() {
                    if (_selected.contains(order.id)) {
                      _selected.remove(order.id);
                    } else {
                      _selected.add(order.id);
                    }
                  })
                : null,
            onReject: order.status == 'pending' ? () => _reject(order) : null,
          ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.selected,
    required this.canSelect,
    this.onSelected,
    this.onReject,
  });

  final SellerOrder order;
  final bool selected;
  final bool canSelect;
  final VoidCallback? onSelected;
  final VoidCallback? onReject;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (order.status) {
      'confirmed' => AppTheme.success,
      'rejected' || 'cancelled' => AppTheme.danger,
      _ => AppTheme.warning,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (canSelect)
                  Checkbox(
                    value: selected,
                    onChanged: (_) => onSelected?.call(),
                    activeColor: AppTheme.kpmMaroon,
                  )
                else
                  const SizedBox(width: 48),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.productTitle,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Buyer: ${order.buyerName}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 22),
            Row(
              children: [
                const Icon(
                  Icons.shopping_bag_outlined,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 8),
                Text('${order.quantity} unit${order.quantity == 1 ? '' : 's'}'),
                const Spacer(),
                Text(
                  'RM ${order.totalValue.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.kpmMaroon,
                  ),
                ),
              ],
            ),
            if (canSelect && onReject != null) ...[
              const SizedBox(height: 11),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onReject,
                  icon: const Icon(Icons.close_rounded, size: 17),
                  label: const Text('Reject'),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.retry});

  final String message;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 110),
        const Icon(
          Icons.error_outline_rounded,
          size: 46,
          color: AppTheme.danger,
        ),
        const SizedBox(height: 14),
        const Center(
          child: Text(
            'Could not load orders',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: OutlinedButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ),
      ],
    );
  }
}
