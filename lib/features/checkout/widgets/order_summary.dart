import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/order.dart';
import '../checkout_controller.dart';

/// Rincian biaya: subtotal, ongkir, diskon, dan total.
class OrderSummary extends StatelessWidget {
  const OrderSummary({super.key, required this.session});

  final CheckoutSession session;

  Widget _row(String label, String value, {Color? valueColor}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(color: valueColor),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = session;
    final isPickup = s.delivery == DeliveryMethod.pickup;

    return Column(
      children: [
        _row('Subtotal produk', formatRupiah(s.subtotal)),
        _row(
          isPickup ? 'Ambil di tempat' : 'Ongkos kirim',
          isPickup ? 'Gratis' : formatRupiah(s.shippingFee),
          valueColor: isPickup ? AppColors.success : null,
        ),
        if (s.discount > 0)
          _row(
            'Diskon voucher',
            '−${formatRupiah(s.discount)}',
            valueColor: AppColors.success,
          ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Divider(height: 1),
        ),
        Row(
          children: [
            Expanded(
              child: Text('Total pembayaran', style: AppTextStyles.title),
            ),
            Text(
              formatRupiah(s.total),
              style: AppTextStyles.price.copyWith(fontSize: 20),
            ),
          ],
        ),
      ],
    );
  }
}
