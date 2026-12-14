import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../cart/cart_controller.dart';
import '../../data/dummy/dummy_categories.dart';
import '../../data/dummy/dummy_products.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/search_field.dart';
import '../../shared/widgets/sliver_product_grid.dart';
import 'widgets/category_row.dart';
import 'widgets/nearest_store_card.dart';
import 'widgets/promo_banner.dart';
import '../notifications/notification_controller.dart';
import '../profile/profile_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _category = 'Semua';

  (String, IconData) get _greeting {
    final h = DateTime.now().hour;
    if (h < 11) return ('Selamat pagi', AppIcons.sun);
    if (h < 15) return ('Selamat siang', AppIcons.sun);
    if (h < 18) return ('Selamat sore', AppIcons.sunset);
    return ('Selamat malam', AppIcons.moon);
  }

  Future<void> _copyPromo() async {
    await Clipboard.setData(const ClipboardData(text: 'LOKAL10'));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Kode LOKAL10 disalin')));
  }

  @override
  Widget build(BuildContext context) {
    final (greeting, greetingIcon) = _greeting;

    final products =
        allProducts()
            .where((p) => _category == 'Semua' || p.category == _category)
            .toList()
          ..sort((a, b) => b.sold.compareTo(a.sold));
    final bestSellers = products.take(4).toList();

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  greeting,
                                  style: AppTextStyles.body.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  greetingIcon,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            ListenableBuilder(
                              listenable: profileController,
                              builder: (context, child) => Text(
                                'Halo, ${profileController.firstName}!',
                                style: AppTextStyles.h1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ListenableBuilder(
                        listenable: notificationController,
                        builder: (context, child) => IconAction(
                          icon: AppIcons.bell,
                          hasDot: notificationController.unreadCount > 0,
                          onTap: () => context.push(AppRoutes.notifications),
                        ),
                      ),
                      ListenableBuilder(
                        listenable: cartController,
                        builder: (context, child) => IconAction(
                          icon: AppIcons.cart,
                          hasDot: cartController.items.isNotEmpty,
                          onTap: () => context.push(AppRoutes.cart),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SearchField(
                    readOnly: true,
                    hint: 'Cari karya, rasa, dan cerita lokal',
                    onTap: () => context.go(AppRoutes.explore),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: CategoryRow(
                categories: dummyCategories,
                selected: _category,
                onSelected: (c) => setState(() => _category = c),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: PromoBanner(onTap: _copyPromo),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Produk Terlaris',
                      style: AppTextStyles.h3.copyWith(fontSize: 20),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.explore),
                    child: Text(
                      'Lihat semua',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: bestSellers.isEmpty
                ? SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Belum ada produk di kategori ini.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  )
                : SliverProductGrid(
                    products: bestSellers,
                    onTap: (p) => context.push(AppRoutes.product(p.id)),
                  ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: NearestStoreCard(
                store: dummyStores.first,
                onTap: () =>
                    context.push(AppRoutes.store(dummyStores.first.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
