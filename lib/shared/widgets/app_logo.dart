import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Logo "EtalaseKU": ikon toko + tulisan (KU berwarna oranye).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 28});

  /// Tinggi ikon. Ukuran tulisan menyesuaikan otomatis.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(AppIcons.store, size: size, color: AppColors.primary),
        SizedBox(width: size * 0.3),
        Text.rich(
          TextSpan(
            style: AppTextStyles.h2.copyWith(
              fontSize: size * 1.05,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
            children: const [
              TextSpan(text: 'Etalase'),
              TextSpan(text: 'KU', style: TextStyle(color: AppColors.primary)),
            ],
          ),
        ),
      ],
    );
  }
}