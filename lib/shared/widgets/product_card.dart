import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/product.dart';
import '../../features/favorites/favorites_controller.dart';
import 'app_icon.dart';
import 'status_badge.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, this.onTap});

  final Product product;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = product;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: Container(
              decoration: BoxDecoration(
                color: p.imageBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(child: SvgPicture.asset(p.image)),
                  ),
                  if (p.badge != null)
                    Positioned(top: 10, left: 10, child: StatusBadge(p.badge!)),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: ListenableBuilder(
                      listenable: favoritesController,
                      builder: (context, child) {
                        final fav = favoritesController.isProductFav(p.id);
                        return GestureDetector(
                          onTap: () => favoritesController.toggleProduct(p.id),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: AnimatedScale(
                              scale: fav ? 1.15 : 1,
                              duration: const Duration(milliseconds: 180),
                              curve: Curves.easeOutBack,
                              child: Center(
                                child: AppIcon(
                                  fav ? AppIcons.heartFilled : AppIcons.heart,
                                  size: 20,
                                  color: fav
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            p.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title,
          ),
          const SizedBox(height: 2),
          Text(formatRupiah(p.price), style: AppTextStyles.price),
          const SizedBox(height: 2),
          Text(
            '${p.storeName} · ${p.city}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption,
          ),
          Text(
            p.sold == 0
                ? 'Produk baru'
                : '★ ${formatRating(p.rating)} · ${p.sold}+ terjual',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
