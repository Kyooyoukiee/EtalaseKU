import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_back_button.dart';

/// Baris atas layar: tombol kembali + judul (+ aksi di kanan, opsional).
/// [eyebrow] = tulisan kecil oranye di atas judul, contoh "MODE PENJUAL".
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.trailing,
    this.eyebrow,
    this.fallbackRoute = AppRoutes.home,
  });

  final String title;
  final Widget? trailing;
  final String? eyebrow;
  final String fallbackRoute;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        children: [
          AppBackButton(fallbackRoute: fallbackRoute),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (eyebrow != null)
                  Text(
                    eyebrow!,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      fontSize: 11,
                    ),
                  ),
                Text(title, style: AppTextStyles.h3.copyWith(fontSize: 20)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
