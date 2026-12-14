import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';

/// Satu baris produk: gambar, nama, varian, harga, dan jumlah.
class OrderLineTile extends StatelessWidget {
  const OrderLineTile({super.key, required this.line});

  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    final p = line.product;

    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: p.imageBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: SvgPicture.asset(p.image, fit: BoxFit.contain),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.title.copyWith(fontSize: 15),
              ),
              Text(
                line.variant,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: 4),
              Text(
                formatRupiah(p.price),
                style: AppTextStyles.price.copyWith(fontSize: 15),
              ),
            ],
          ),
        ),
        Text(
          '${line.quantity} ×',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
