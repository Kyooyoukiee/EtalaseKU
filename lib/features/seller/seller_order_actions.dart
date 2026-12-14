import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/status_badge.dart';
import 'seller_order.dart';
import 'seller_orders_controller.dart';

/// Teks dan warna lencana untuk sebuah pesanan.
({String label, BadgeTone tone}) orderBadge(SellerOrder o) {
  if (o.needsVerification) {
    return (label: 'Perlu verifikasi', tone: BadgeTone.orange);
  }
  final tone = switch (o.status) {
    SellerOrderStatus.ready || SellerOrderStatus.completed => BadgeTone.green,
    SellerOrderStatus.rejected => BadgeTone.red,
    _ => BadgeTone.orange,
  };
  return (label: o.status.label, tone: tone);
}

void acceptOrderFlow(BuildContext context, SellerOrder o) {
  sellerOrders.accept(o);
  showMessage(
    context,
    'Pesanan #${o.number} diterima. Silakan siapkan pesanannya.',
  );
}

void confirmPaymentFlow(BuildContext context, SellerOrder o) {
  sellerOrders.confirmPayment(o);
  showMessage(context, 'Pembayaran dikonfirmasi. Pesanan masuk ke Diproses.');
}

void markReadyFlow(BuildContext context, SellerOrder o) {
  sellerOrders.markReady(o);
  showMessage(context, 'Pembeli diberi tahu bahwa pesanan siap diambil.');
}

void markShippedFlow(BuildContext context, SellerOrder o) {
  sellerOrders.markShipped(o);
  showMessage(context, 'Pesanan ditandai dikirim.');
}

void completeFlow(BuildContext context, SellerOrder o) {
  sellerOrders.complete(o);
  showMessage(
    context,
    'Pesanan selesai. ${formatRupiah(o.subtotal)} masuk ke saldomu.',
  );
}

Future<void> rejectOrderFlow(BuildContext context, SellerOrder o) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Tolak pesanan?'),
      content: Text(
        o.paid
            ? 'Pesanan #${o.number} akan ditolak dan dana dikembalikan ke pembeli.'
            : 'Pesanan #${o.number} akan ditolak. Pembeli akan diberi tahu.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Tolak', style: TextStyle(color: AppColors.error)),
        ),
      ],
    ),
  );
  if (yes != true || !context.mounted) return;
  sellerOrders.reject(o);
  showMessage(context, 'Pesanan #${o.number} ditolak');
}
