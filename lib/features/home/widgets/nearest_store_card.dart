import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/store.dart';

class NearestStoreCard extends StatelessWidget {
  const NearestStoreCard({super.key, required this.store, this.onTap});

  final Store store;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final distance = store.distanceKm.toString().replaceAll('.', ',');

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(AppIcons.store, size: 30, color: AppColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Toko Terdekat · ${store.name}',
                    style: AppTextStyles.title.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '★ ${formatRating(store.rating)} · ${store.area} · $distance km',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            const Icon(AppIcons.chevronRight, size: 22),
          ],
        ),
      ),
    );
  }
}