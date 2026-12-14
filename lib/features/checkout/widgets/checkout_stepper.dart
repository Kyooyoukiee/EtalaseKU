import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Penunjuk langkah: Alamat — Pembayaran — Selesai. [current] = 0, 1, atau 2.
class CheckoutStepper extends StatelessWidget {
  const CheckoutStepper({super.key, required this.current});

  final int current;

  static const _steps = [
    ('Alamat', AppIcons.pin),
    ('Pembayaran', AppIcons.creditCard),
    ('Selesai', AppIcons.checkCircle),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _steps.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 1.5,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: i <= current ? AppColors.primaryTint : AppColors.border,
              ),
            ),
          Icon(
            _steps[i].$2,
            size: 20,
            color: i <= current ? AppColors.primary : AppColors.textHint,
          ),
          const SizedBox(width: 6),
          Text(
            _steps[i].$1,
            style: AppTextStyles.caption.copyWith(
              fontSize: 13,
              fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
              color: i <= current
                  ? AppColors.primaryDark
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
