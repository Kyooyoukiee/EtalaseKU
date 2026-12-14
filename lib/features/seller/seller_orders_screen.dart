import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_tabs.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/order_line_tile.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/status_badge.dart';
import 'seller_order.dart';
import 'seller_order_actions.dart';
import 'seller_orders_controller.dart';

class SellerOrdersScreen extends StatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  State<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen> {
  int _tab = 0;

  List<SellerOrder> _forTab(int tab, List<SellerOrder> all) => all.where((o) {
    switch (tab) {
      case 0:
        return o.status == SellerOrderStatus.fresh;
      case 1:
        return o.status == SellerOrderStatus.processing;
      case 2:
        return o.status == SellerOrderStatus.ready ||
            o.status == SellerOrderStatus.shipped;
      default:
        return o.status == SellerOrderStatus.completed ||
            o.status == SellerOrderStatus.rejected;
    }
  }).toList();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sellerOrders,
      builder: (context, child) {
        final all = sellerOrders.orders;
        final shown = _forTab(_tab, all);
        final labels = [
          'Baru (${_forTab(0, all).length})',
          'Diproses (${_forTab(1, all).length})',
          'Siap (${_forTab(2, all).length})',
          'Selesai',
        ];
        const emptyText = [
          'Pesanan baru dari pembeli akan muncul di sini.',
          'Pesanan yang sedang kamu siapkan akan muncul di sini.',
          'Pesanan yang siap diambil atau sedang dikirim akan muncul di sini.',
          'Pesanan yang sudah selesai atau ditolak akan muncul di sini.',
        ];

        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'MODE PENJUAL',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                          ),
                          Text('Pesanan Masuk', style: AppTextStyles.h1),
                        ],
                      ),
                    ),
                    IconAction(
                      icon: AppIcons.filter,
                      onTap: () =>
                          showMessage(context, 'Filter pesanan belum tersedia'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: AppTabs(
                  labels: labels,
                  selected: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? SingleChildScrollView(
                        child: EmptyState(
                          illustration: 'assets/illustrations/empty_orders.svg',
                          title: 'Belum ada pesanan',
                          message: emptyText[_tab],
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                        children: [
                          Text(
                            'Ringkasan pesanan yang perlu tindakanmu',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          for (final o in shown) _OrderCard(order: o),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final SellerOrder order;

  Widget? _actions(BuildContext context) {
    final o = order;
    void detail() => context.push(AppRoutes.sellerOrderDetail(o.number));

    switch (o.status) {
      case SellerOrderStatus.fresh:
        if (o.needsVerification) {
          return PrimaryButton(label: 'Periksa Pembayaran', onPressed: detail);
        }
        return Row(
          children: [
            Expanded(
              child: PrimaryButton(
                label: 'Tolak',
                outlined: true,
                onPressed: () => rejectOrderFlow(context, o),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: 'Terima',
                onPressed: () => acceptOrderFlow(context, o),
              ),
            ),
          ],
        );
      case SellerOrderStatus.processing:
        return PrimaryButton(
          label: o.isPickup ? 'Tandai Siap Diambil' : 'Tandai Dikirim',
          onPressed: () => o.isPickup
              ? markReadyFlow(context, o)
              : markShippedFlow(context, o),
        );
      case SellerOrderStatus.ready:
        return PrimaryButton(
          label: 'Tandai Selesai',
          outlined: true,
          onPressed: () => completeFlow(context, o),
        );
      case SellerOrderStatus.shipped:
        return PrimaryButton(
          label: 'Lihat Detail',
          outlined: true,
          onPressed: detail,
        );
      case SellerOrderStatus.completed:
      case SellerOrderStatus.rejected:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = order;
    final badge = orderBadge(o);
    final action = _actions(context);

    return GestureDetector(
      onTap: () => context.push(AppRoutes.sellerOrderDetail(o.number)),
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
                    '${o.buyerName} · #${o.number}',
                    style: AppTextStyles.title.copyWith(fontSize: 15),
                  ),
                ),
                StatusBadge(badge.label, tone: badge.tone),
              ],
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
            const SizedBox(height: 10),
            Text(
              '${o.delivery.label} · ${o.paymentSummary}',
              style: AppTextStyles.caption.copyWith(fontSize: 13),
            ),
            if (action != null) ...[const SizedBox(height: 12), action],
          ],
        ),
      ),
    );
  }
}
