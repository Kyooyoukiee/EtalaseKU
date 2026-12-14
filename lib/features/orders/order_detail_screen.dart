import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../data/models/order.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/order_line_tile.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/status_badge.dart';
import '../chat/chat_controller.dart';
import 'order_controller.dart';
import 'order_ui.dart';
import 'widgets/order_timeline.dart';
import '../seller/seller_controller.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.number});

  final String number;

  String _headline(Order o) => switch (o.status) {
    OrderStatus.readyPickup => 'Karyamu sudah menunggu!',
    OrderStatus.shipped => 'Pesananmu sedang diantar',
    OrderStatus.processing => 'Pesananmu sedang disiapkan',
    OrderStatus.unpaid => 'Selesaikan pembayaranmu',
    OrderStatus.completed => 'Pesanan selesai',
    OrderStatus.cancelled => 'Pesanan dibatalkan',
  };

  String _subline(Order o) => switch (o.status) {
    OrderStatus.readyPickup => 'Ambil di ${o.storeName}. ${o.fulfillmentInfo}',
    OrderStatus.shipped => 'Kurir sedang mengantar ke alamatmu.',
    OrderStatus.processing => 'Penjual sedang menyiapkan pesananmu.',
    OrderStatus.unpaid =>
      'Pembayaran ${o.paymentName} sedang menunggu verifikasi penjual.',
    OrderStatus.completed => 'Terima kasih sudah mendukung karya lokal.',
    OrderStatus.cancelled => 'Pesanan ini tidak dilanjutkan.',
  };

  IconData _payIcon(PaymentMethod m) => switch (m) {
    PaymentMethod.qris => AppIcons.qrCode,
    PaymentMethod.bank => AppIcons.bank,
    PaymentMethod.ewallet => AppIcons.wallet,
    PaymentMethod.cod || PaymentMethod.payAtPickup => AppIcons.cash,
  };

  List<TimelineStep> _steps(Order o) {
    String at(int min) => formatTime(o.createdAt.add(Duration(minutes: min)));
    final created = TimelineStep(
      'Pesanan dibuat',
      '${at(0)} · Pesanan diterima sistem',
      done: true,
    );

    if (o.status == OrderStatus.cancelled) {
      return [
        TimelineStep(
          'Pesanan dibatalkan',
          '${at(30)} · Pesanan tidak dilanjutkan',
          done: true,
        ),
        created,
      ];
    }

    final rank = switch (o.status) {
      OrderStatus.unpaid => 0,
      OrderStatus.processing => 1,
      OrderStatus.shipped || OrderStatus.readyPickup => 2,
      _ => 3,
    };
    final online =
        o.payment == PaymentMethod.qris ||
        o.payment == PaymentMethod.bank ||
        o.payment == PaymentMethod.ewallet;
    final pickup = o.delivery == DeliveryMethod.pickup;

    return [
      TimelineStep(
        'Pesanan selesai',
        '${at(120)} · Terima kasih sudah berbelanja',
        done: rank >= 3,
      ),
      TimelineStep(
        pickup ? 'Siap diambil' : 'Pesanan dikirim',
        rank >= 2
            ? '${at(40)} · ${pickup ? 'Silakan datang ke toko' : 'Kurir sedang mengantar'}'
            : (pickup
                  ? 'Kami kabari saat pesanan siap'
                  : 'Kurir akan mengantar pesananmu'),
        done: rank >= 2,
      ),
      TimelineStep(
        'Pesanan diproses',
        rank >= 1
            ? '${at(15)} · Pesanan disiapkan ${o.storeName}'
            : 'Menunggu penjual menyiapkan pesanan',
        done: rank >= 1,
      ),
      if (online)
        TimelineStep(
          o.paid ? 'Pembayaran berhasil' : 'Menunggu pembayaran',
          o.paid
              ? '${at(2)} · ${formatRupiah(o.total)} via ${o.paymentName}'
              : 'Selesaikan pembayaran agar pesanan diproses',
          done: o.paid,
        )
      else
        TimelineStep(
          'Konfirmasi penjual',
          rank >= 1
              ? '${at(5)} · Pesanan dikonfirmasi'
              : 'Menunggu penjual mengonfirmasi',
          done: rank >= 1,
        ),
      created,
    ];
  }

  Future<void> _cancel(BuildContext context, Order o) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan pesanan?'),
        content: const Text('Pesanan yang dibatalkan tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Ya, batalkan',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (yes == true) orderController.cancel(o);
  }

  void _chat(BuildContext context, Order o) {
    final line = o.lines.first;
    context.push(
      AppRoutes.chatRoom(o.storeId),
      extra: ChatArgs(
        product: line.product,
        variant: line.variant,
        quantity: line.quantity,
        orderNumber: o.number,
      ),
    );
  }

  Widget? _bottom(BuildContext context, Order o) {
    switch (o.status) {
      case OrderStatus.readyPickup:
      case OrderStatus.shipped:
        return PrimaryButton(
          label: 'Pesanan Diterima',
          onPressed: () {
            orderController.confirmReceived(o);
            showMessage(
              context,
              'Pesanan selesai. Jangan lupa beri ulasan ya!',
            );
          },
        );
      case OrderStatus.completed when !o.reviewed:
        return PrimaryButton(
          label: 'Beri Ulasan',
          onPressed: () => context.push(AppRoutes.orderReview(o.number)),
        );
      case OrderStatus.completed:
      case OrderStatus.cancelled:
        return PrimaryButton(
          label: 'Beli Lagi',
          onPressed: () =>
              context.push(AppRoutes.product(o.lines.first.product.id)),
        );
      case OrderStatus.unpaid:
        return PrimaryButton(
          label: 'Batalkan Pesanan',
          outlined: true,
          onPressed: () => _cancel(context, o),
        );
      case OrderStatus.processing:
        return PrimaryButton(
          label: 'Chat Penjual',
          outlined: true,
          onPressed: () => _chat(context, o),
        );
    }
  }

  Widget _cardBox({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );

  Widget _infoRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 24, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.title.copyWith(fontSize: 15),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              trailing,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (onTap != null)
              const Icon(
                AppIcons.chevronRight,
                size: 18,
                color: AppColors.textSecondary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _costRow(String label, String value, {Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Text(value, style: AppTextStyles.bodyMedium.copyWith(color: color)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: orderController,
      builder: (context, child) {
        final o = orderController.byNumber(number);

        if (o == null) {
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  const ScreenHeader(
                    title: 'Detail Pesanan',
                    fallbackRoute: AppRoutes.orders,
                  ),
                  Expanded(
                    child: EmptyState(
                      illustration: 'assets/illustrations/empty_orders.svg',
                      title: 'Pesanan tidak ditemukan',
                      message: 'Pesanan ini mungkin sudah tidak tersedia.',
                      actionLabel: 'Ke Pesanan Saya',
                      onAction: () => context.go(AppRoutes.orders),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final store = storeById(o.storeId);
        final bottom = _bottom(context, o);
        final isPickup = o.delivery == DeliveryMethod.pickup;
        final isOwnStore = sellerController.ownsStore(o.storeId);
        final canAdvance =
            !isOwnStore &&
            (o.status == OrderStatus.unpaid ||
                o.status == OrderStatus.processing);

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const ScreenHeader(
                  title: 'Detail Pesanan',
                  fallbackRoute: AppRoutes.orders,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.primaryTint),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StatusBadge(
                                o.status.label,
                                tone: toneFor(o.status),
                              ),
                              const SizedBox(height: 12),
                              Text(_headline(o), style: AppTextStyles.h2),
                              const SizedBox(height: 6),
                              Text(_subline(o), style: AppTextStyles.body),
                              const SizedBox(height: 10),
                              Text(
                                '#${o.number} · ${formatDate(o.createdAt)}',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        OrderTimeline(steps: _steps(o)),
                        const SizedBox(height: 24),
                        _cardBox(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final line in o.lines) ...[
                                OrderLineTile(line: line),
                                const SizedBox(height: 12),
                              ],
                              if (o.note.isNotEmpty) ...[
                                Text(
                                  'Catatan: ${o.note}',
                                  style: AppTextStyles.caption,
                                ),
                                const SizedBox(height: 4),
                              ],
                              const Divider(height: 16),
                              _infoRow(
                                icon: AppIcons.store,
                                title: o.storeName,
                                subtitle: store?.address ?? '',
                                trailing: 'Chat Penjual',
                                onTap: () => _chat(context, o),
                              ),
                              _infoRow(
                                icon: _payIcon(o.payment),
                                title: 'Pembayaran ${o.paymentName}',
                                subtitle: o.paid
                                    ? 'Lunas · ${formatDate(o.createdAt)}, ${formatTime(o.createdAt.add(const Duration(minutes: 2)))}'
                                    : o.paymentBadge,
                                trailing: formatRupiah(o.total),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _costRow('Subtotal produk', formatRupiah(o.subtotal)),
                        _costRow(
                          isPickup ? 'Ambil di tempat' : 'Ongkos kirim',
                          isPickup ? 'Gratis' : formatRupiah(o.shippingFee),
                          color: isPickup ? AppColors.success : null,
                        ),
                        if (o.discount > 0)
                          _costRow(
                            'Diskon voucher',
                            '−${formatRupiah(o.discount)}',
                            color: AppColors.success,
                          ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Total pembayaran',
                                style: AppTextStyles.title,
                              ),
                            ),
                            Text(
                              formatRupiah(o.total),
                              style: AppTextStyles.price.copyWith(fontSize: 20),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isPickup
                              ? 'Tunjukkan nomor pesanan saat mengambil produk. Jangan lupa beri ulasan setelah diterima.'
                              : 'Pastikan paketmu sesuai sebelum menekan Pesanan Diterima. Jangan lupa beri ulasan setelah diterima.',
                          style: AppTextStyles.caption.copyWith(fontSize: 13),
                        ),
                        if (canAdvance)
                          Center(
                            child: TextButton(
                              onPressed: () => orderController.advance(o),
                              child: Text(
                                'Demo: majukan status pesanan',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (bottom != null) BottomActionBar(child: bottom),
              ],
            ),
          ),
        );
      },
    );
  }
}
