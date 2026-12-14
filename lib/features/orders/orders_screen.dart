import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../data/models/order.dart';
import '../../shared/widgets/app_tabs.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/order_line_tile.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/status_badge.dart';
import 'order_controller.dart';
import 'order_ui.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const _tabs = <(String, List<OrderStatus>)>[
    ('Belum Bayar', [OrderStatus.unpaid]),
    ('Diproses', [OrderStatus.processing]),
    ('Dikirim / Siap Diambil', [OrderStatus.shipped, OrderStatus.readyPickup]),
    ('Selesai', [OrderStatus.completed]),
    ('Dibatalkan', [OrderStatus.cancelled]),
  ];

  late int _tab = _tabFor(orderController.orders.firstOrNull?.status);
  late int _known = orderController.orders.length;

  static int _tabFor(OrderStatus? status) {
    if (status == null) return 0;
    final i = _tabs.indexWhere((t) => t.$2.contains(status));
    return i < 0 ? 0 : i;
  }

  @override
  void initState() {
    super.initState();
    orderController.addListener(_onOrders);
  }

  @override
  void dispose() {
    orderController.removeListener(_onOrders);
    super.dispose();
  }

  /// Kalau ada pesanan baru, langsung pindah ke tab-nya.
  void _onOrders() {
    final list = orderController.orders;
    if (list.length > _known) _tab = _tabFor(list.first.status);
    _known = list.length;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final all = orderController.orders;
    final statuses = _tabs[_tab].$2;
    final shown = all.where((o) => statuses.contains(o.status)).toList();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(
              children: [
                Expanded(child: Text('Pesanan Saya', style: AppTextStyles.h1)),
                IconAction(
                  icon: AppIcons.search,
                  onTap: () =>
                      showMessage(context, 'Pencarian pesanan belum tersedia'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: AppTabs(
              labels: [for (final t in _tabs) t.$1],
              selected: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? SingleChildScrollView(
                    child: all.isEmpty
                        ? EmptyState(
                            illustration:
                                'assets/illustrations/empty_orders.svg',
                            title: 'Belum ada cerita belanja',
                            message: 'Pesananmu akan muncul di sini. Dukung usaha lokal dengan belanja pertama hari ini.',
                            actionLabel: 'Jelajahi Produk',
                            onAction: () => context.go(AppRoutes.explore),
                          )
                        : EmptyState(
                            illustration:
                                'assets/illustrations/empty_orders.svg',
                            title: 'Belum ada pesanan',
                            message:
                                'Pesanan dengan status “${_tabs[_tab].$1}” akan muncul di sini.',
                          ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    children: [
                      for (final o in shown) _OrderCard(order: o),
                      Center(
                        child: Text(
                          'Semua pesananmu tersimpan aman di sini.',
                          style: AppTextStyles.caption.copyWith(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  Widget _action(BuildContext context) {
    final o = order;
    void goDetail() => context.push(AppRoutes.orderDetail(o.number));

    switch (o.status) {
      case OrderStatus.readyPickup:
      case OrderStatus.shipped:
        return PrimaryButton(label: 'Lacak Pesanan', onPressed: goDetail);
      case OrderStatus.completed when !o.reviewed:
        return PrimaryButton(
          label: 'Beri Ulasan',
          onPressed: () => context.push(AppRoutes.orderReview(o.number)),
        );
      case OrderStatus.completed:
      case OrderStatus.cancelled:
        return PrimaryButton(
          label: 'Beli Lagi',
          outlined: true,
          onPressed: () =>
              context.push(AppRoutes.product(o.lines.first.product.id)),
        );
      case OrderStatus.unpaid:
      case OrderStatus.processing:
        return PrimaryButton(
          label: 'Lihat Detail',
          outlined: true,
          onPressed: goDetail,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = order;
    final count = o.lines.fold(0, (sum, l) => sum + l.quantity);

    return GestureDetector(
      onTap: () => context.push(AppRoutes.orderDetail(o.number)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    o.storeName,
                    style: AppTextStyles.title.copyWith(fontSize: 15),
                  ),
                ),
                StatusBadge(o.status.label, tone: toneFor(o.status)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '#${o.number} · ${formatDate(o.createdAt)}',
              style: AppTextStyles.caption,
            ),
            const SizedBox(height: 12),
            OrderLineTile(line: o.lines.first),
            if (o.lines.length > 1) ...[
              const SizedBox(height: 8),
              Text(
                '+${o.lines.length - 1} produk lainnya',
                style: AppTextStyles.caption,
              ),
            ],
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$count produk · ${o.delivery.label}',
                    style: AppTextStyles.caption.copyWith(fontSize: 13),
                  ),
                ),
                Text(
                  formatRupiah(o.total),
                  style: AppTextStyles.title.copyWith(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _action(context),
          ],
        ),
      ),
    );
  }
}
