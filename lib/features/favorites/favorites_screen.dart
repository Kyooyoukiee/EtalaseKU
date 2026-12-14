import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../data/dummy/dummy_products.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../data/models/product.dart';
import '../../data/models/store.dart';
import '../../shared/widgets/app_tabs.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/sliver_product_grid.dart';
import '../../shared/widgets/store_avatar.dart';
import 'favorites_controller.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: favoritesController,
          builder: (context, child) {
            final products = [
              for (final id in favoritesController.productIds) ?productById(id),
            ];
            final stores = [
              for (final id in favoritesController.storeIds) ?storeById(id),
            ];

            return Column(
              children: [
                ScreenHeader(
                  title: 'Favorit',
                  trailing: IconAction(
                    icon: AppIcons.search,
                    onTap: () => showMessage(
                      context,
                      'Pencarian favorit belum tersedia',
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                  child: AppTabs(
                    labels: [
                      'Produk (${products.length})',
                      'Toko (${stores.length})',
                    ],
                    selected: _tab,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                ),
                Expanded(
                  child: _tab == 0
                      ? _productsTab(products)
                      : _storesTab(stores),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _productsTab(List<Product> products) {
    if (products.isEmpty) {
      return EmptyState(
        illustration: 'assets/illustrations/empty_search.svg',
        title: 'Belum ada favorit',
        message: 'Ketuk ikon hati di produk untuk menyimpannya di sini.',
        actionLabel: 'Jelajahi Produk',
        onAction: () => context.go(AppRoutes.explore),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Text(
              'Simpan yang kamu suka, temukan lagi nanti.',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverProductGrid(
            products: products,
            onTap: (p) => context.push(AppRoutes.product(p.id)),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _storesTab(List<Store> stores) {
    if (stores.isEmpty) {
      return EmptyState(
        illustration: 'assets/illustrations/empty_search.svg',
        title: 'Belum mengikuti toko',
        message: 'Ikuti toko favoritmu supaya mudah ditemukan lagi.',
        actionLabel: 'Jelajahi Produk',
        onAction: () => context.go(AppRoutes.explore),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        Text('Toko favoritmu', style: AppTextStyles.h3),
        const SizedBox(height: 12),
        for (final s in stores)
          GestureDetector(
            onTap: () => context.push(AppRoutes.store(s.id)),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  StoreAvatar(store: s, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: AppTextStyles.title.copyWith(fontSize: 15),
                        ),
                        Text(
                          '★ ${formatRating(s.rating)} · ${s.kind} · ${s.distanceKm.toString().replaceAll('.', ',')} km',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => favoritesController.toggleFollow(s.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Mengikuti',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            'Produk dan toko pilihanmu tersimpan dalam satu tempat.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption.copyWith(fontSize: 13),
          ),
        ),
      ],
    );
  }
}
