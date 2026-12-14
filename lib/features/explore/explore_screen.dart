import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/dummy/dummy_products.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/search_field.dart';
import '../../shared/widgets/sliver_product_grid.dart';
import 'product_filter.dart';
import 'widgets/filter_sheet.dart';

import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../cart/cart_controller.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const _chips = ['Semua', 'Karya', 'Makanan', 'Minuman', 'Fashion'];

  final _search = TextEditingController();
  ProductFilter _filter = const ProductFilter();
  ProductSort _sort = ProductSort.popular;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _openFilter() async {
    final result = await FilterSheet.show(
      context,
      initial: _filter,
      allProducts: allProducts(),
    );
    if (result != null) setState(() => _filter = result);
  }

  void _resetAll() {
    _search.clear();
    setState(() => _filter = const ProductFilter());
  }

  @override
  Widget build(BuildContext context) {
    final results = _filter.apply(allProducts(), _sort);
    final query = _filter.query.trim();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(
              children: [
                Expanded(child: Text('Jelajah', style: AppTextStyles.h1)),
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
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Row(
              children: [
                Expanded(
                  child: SearchField(
                    controller: _search,
                    hint: 'Cari produk lokal',
                    onChanged: (v) =>
                        setState(() => _filter = _filter.copyWith(query: v)),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _openFilter,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          AppIcons.filter,
                          size: 24,
                          color: AppColors.primary,
                        ),
                        if (_filter.hasAdvanced)
                          Positioned(
                            right: 12,
                            top: 12,
                            child: Container(
                              width: 9,
                              height: 9,
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primarySoft,
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: _chips.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, i) => AppChip(
                label: _chips[i],
                selected: _filter.category == _chips[i],
                onTap: () => setState(
                  () => _filter = _filter.copyWith(category: _chips[i]),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${results.length} produk ditemukan',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                PopupMenuButton<ProductSort>(
                  initialValue: _sort,
                  onSelected: (s) => setState(() => _sort = s),
                  itemBuilder: (context) => [
                    for (final s in ProductSort.values)
                      PopupMenuItem(value: s, child: Text(s.label)),
                  ],
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _sort.label,
                        style: AppTextStyles.label.copyWith(fontSize: 14),
                      ),
                      const SizedBox(width: 4),
                      const Icon(AppIcons.chevronDown, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? SingleChildScrollView(
                    child: EmptyState(
                      illustration: 'assets/illustrations/empty_search.svg',
                      title: 'Belum ketemu yang pas',
                      message: query.isEmpty
                          ? 'Tidak ada produk yang cocok. Coba perluas filter pencarianmu.'
                          : 'Tidak ada hasil untuk “$query”. Coba kata kunci lain atau perluas filter pencarianmu.',
                      actionLabel: 'Reset pencarian',
                      onAction: _resetAll,
                    ),
                  )
                : CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        sliver: SliverProductGrid(
                          products: results,
                          onTap: (p) => context.push(AppRoutes.product(p.id)),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
