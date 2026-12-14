import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/order_line_tile.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/status_badge.dart';
import 'seller_order.dart';
import 'seller_order_actions.dart';
import 'seller_orders_controller.dart';
import 'seller_chat_controller.dart';

class SellerOrderDetailScreen extends StatelessWidget {
  const SellerOrderDetailScreen({super.key, required this.number});

  final String number;

  (String, String) _banner(SellerOrder o) => switch (o.status) {
    SellerOrderStatus.fresh when o.needsVerification => (
      'Periksa bukti pembayaran',
      'Pembeli mengunggah bukti transfer. Cocokkan dengan mutasi rekening sebelum konfirmasi.',
    ),
    SellerOrderStatus.fresh => (
      'Pesanan baru',
      'Terima pesanan ini untuk mulai menyiapkannya, atau tolak kalau tidak bisa dipenuhi.',
    ),
    SellerOrderStatus.processing => (
      'Siapkan pesanan',
      o.isPickup
          ? 'Tandai siap diambil setelah pesanan selesai disiapkan.'
          : 'Tandai dikirim setelah pesanan diserahkan ke kurir.',
    ),
    SellerOrderStatus.ready => (
      'Menunggu diambil',
      'Tandai selesai setelah pembeli mengambil pesanannya.',
    ),
    SellerOrderStatus.shipped => (
      'Sedang dikirim',
      o.buyerOrderNumber != null
          ? 'Menunggu pembeli menekan Pesanan Diterima.'
          : 'Pesanan dalam perjalanan ke pembeli.',
    ),
    SellerOrderStatus.completed => (
      'Pesanan selesai',
      '${formatRupiah(o.subtotal)} sudah masuk ke saldomu.',
    ),
    SellerOrderStatus.rejected => (
      'Pesanan ditolak',
      'Pesanan ini tidak dilanjutkan.',
    ),
  };

  IconData _payIcon(PaymentMethod m) => switch (m) {
    PaymentMethod.qris => AppIcons.qrCode,
    PaymentMethod.bank => AppIcons.bank,
    PaymentMethod.ewallet => AppIcons.wallet,
    PaymentMethod.cod || PaymentMethod.payAtPickup => AppIcons.cash,
  };

  Future<void> _showProof(BuildContext context, SellerOrder o) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bukti transfer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.imagePlus, size: 36, color: AppColors.primary),
                  SizedBox(height: 8),
                  Text('bukti_transfer.jpg'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text('Nominal ${formatRupiah(o.total)} · ${o.paymentName}'),
            const SizedBox(height: 4),
            Text(
              'Pratinjau simulasi, foto asli belum tersedia.',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget? _bottom(BuildContext context, SellerOrder o) {
    switch (o.status) {
      case SellerOrderStatus.fresh:
        if (o.needsVerification) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                label: 'Konfirmasi Pembayaran',
                onPressed: () => confirmPaymentFlow(context, o),
              ),
              TextButton(
                onPressed: () => rejectOrderFlow(context, o),
                child: Text(
                  'Tolak pesanan',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          );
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
          onPressed: () => completeFlow(context, o),
        );
      case SellerOrderStatus.shipped:
        // Pesanan contoh tidak punya pembeli sungguhan, jadi disediakan tombol demo.
        if (o.buyerOrderNumber != null) return null;
        return PrimaryButton(
          label: 'Demo: Pembeli Menerima Pesanan',
          outlined: true,
          onPressed: () => completeFlow(context, o),
        );
      case SellerOrderStatus.completed:
      case SellerOrderStatus.rejected:
        return null;
    }
  }

  Widget _box({required Widget child}) => Container(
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
    String? trailing,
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
            if (trailing != null) ...[
              const SizedBox(width: 8),
              Text(
                trailing,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sellerOrders,
      builder: (context, child) {
        final o = sellerOrders.byNumber(number);

        if (o == null) {
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  const ScreenHeader(
                    title: 'Detail Pesanan',
                    eyebrow: 'MODE PENJUAL',
                    fallbackRoute: AppRoutes.sellerOrders,
                  ),
                  Expanded(
                    child: EmptyState(
                      illustration: 'assets/illustrations/empty_orders.svg',
                      title: 'Pesanan tidak ditemukan',
                      message: 'Pesanan ini mungkin sudah tidak tersedia.',
                      actionLabel: 'Ke Pesanan Masuk',
                      onAction: () => context.go(AppRoutes.sellerOrders),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final badge = orderBadge(o);
        final (bannerTitle, bannerBody) = _banner(o);
        final bottom = _bottom(context, o);
        final proofTime = o.createdAt.add(const Duration(minutes: 2));

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const ScreenHeader(
                  title: 'Detail Pesanan',
                  eyebrow: 'MODE PENJUAL',
                  fallbackRoute: AppRoutes.sellerOrders,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '#${o.number} · ${formatDate(o.createdAt)}',
                                style: AppTextStyles.title,
                              ),
                            ),
                            StatusBadge(badge.label, tone: badge.tone),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.primaryTint),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(bannerTitle, style: AppTextStyles.h2),
                              const SizedBox(height: 6),
                              Text(bannerBody, style: AppTextStyles.body),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _box(
                          child: Column(
                            children: [
                              _infoRow(
                                icon: AppIcons.user,
                                title: o.buyerName,
                                subtitle: o.buyerPhone,
                                trailing: 'Chat',
                                onTap: () {
                                  final chat = sellerChats.openFor(
                                    buyerName: o.buyerName,
                                    buyerPhone: o.buyerPhone,
                                  );
                                  context.push(
                                    AppRoutes.sellerChatRoom(chat.id),
                                    extra: o.number,
                                  );
                                },
                              ),
                              _infoRow(
                                icon: o.isPickup
                                    ? AppIcons.store
                                    : AppIcons.truck,
                                title: o.delivery.label,
                                subtitle: o.fulfillmentInfo,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _box(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final line in o.lines) ...[
                                OrderLineTile(line: line),
                                const SizedBox(height: 10),
                              ],
                              if (o.note.isNotEmpty)
                                Text(
                                  'Catatan: ${o.note}',
                                  style: AppTextStyles.caption,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _box(
                          child: Column(
                            children: [
                              _infoRow(
                                icon: _payIcon(o.payment),
                                title: o.paymentName,
                                subtitle: o.needsVerification
                                    ? 'Menunggu konfirmasi penjual'
                                    : o.paymentSummary,
                              ),
                              if (o.hasProof) ...[
                                const Divider(height: 12),
                                _infoRow(
                                  icon: AppIcons.imagePlus,
                                  title: 'bukti_transfer.jpg',
                                  subtitle:
                                      'Diunggah ${formatDate(proofTime)}, ${formatTime(proofTime)}',
                                  trailing: 'Lihat',
                                  onTap: () => _showProof(context, o),
                                ),
                              ],
                              const Divider(height: 20),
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
                                    style: AppTextStyles.price.copyWith(
                                      fontSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Pendapatanmu dari pesanan ini',
                                      style: AppTextStyles.caption,
                                    ),
                                  ),
                                  Text(
                                    formatRupiah(o.subtotal),
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (o.needsVerification) ...[
                          const SizedBox(height: 16),
                          Text(
                            'Setelah dikonfirmasi, status pesanan berubah menjadi Diproses.',
                            style: AppTextStyles.caption.copyWith(fontSize: 13),
                          ),
                        ],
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
