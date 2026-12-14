import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SPESIAL TETANGGA',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('Dukung karya lokal.', style: AppTextStyles.h2),
                  const SizedBox(height: 8),
                  Text(
                    'Diskon 10% · kode LOKAL10 →',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryDark,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            SvgPicture.asset('assets/illustrations/store.svg', width: 108),
          ],
        ),
      ),
    );
  }
}