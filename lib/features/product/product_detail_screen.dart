import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/dummy/dummy_products.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../data/models/product.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/status_badge.dart';
import '../cart/cart_controller.dart';
import '../checkout/checkout_controller.dart';
import '../chat/chat_controller.dart';
import '../favorites/favorites_controller.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final Product? _product = productById(widget.productId);
  late String _variant = _product?.variants.first ?? '';
  int _qty = 1;
  bool get _fav => favoritesController.isProductFav(widget.productId);

  void _addToCart() {
    final p = _product;
    if (p == null) return;
    cartController.add(p, _variant, _qty);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Ditambahkan ke keranjang'),
          action: SnackBarAction(
            label: 'Lihat',
            onPressed: () => context.push(AppRoutes.cart),
          ),
        ),
      );
  }

  void _buyNow() {
    final p = _product;
    if (p == null) return;
    if (checkout.startDirect(p, _variant, _qty)) {
      context.push(AppRoutes.checkout);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _product;
    if (p == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Detail Produk'),
              Expanded(
                child: EmptyState(
                  illustration: 'assets/illustrations/empty_search.svg',
                  title: 'Produk tidak ditemukan',
                  message: 'Produk ini mungkin sudah tidak tersedia.',
                  actionLabel: 'Kembali ke beranda',
                  onAction: () => context.go(AppRoutes.home),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final store = storeById(p.storeId);
    final closed = store != null && !store.isOpen;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: 'Detail Produk',
              trailing: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(
                  () => favoritesController.toggleProduct(widget.productId),
                ),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: AnimatedScale(
                    scale: _fav ? 1.15 : 1,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      _fav ? AppIcons.heartFilled : AppIcons.heart,
                      size: 26,
                      color: _fav ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Gallery(product: p),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            p.name,
                            style: AppTextStyles.h1.copyWith(fontSize: 24),
                          ),
                        ),
                        if (p.badge != null) StatusBadge(p.badge!),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatRupiah(p.price),
                      style: AppTextStyles.price.copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.sold == 0
                          ? 'Produk baru · belum ada penjualan'
                          : '★ ${formatRating(p.rating)} (${p.reviewCount} ulasan) · ${p.sold}+ terjual',
                      style: AppTextStyles.caption.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.variantLabel} · $_variant',
                                style: AppTextStyles.label,
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final v in p.variants)
                                    AppChip(
                                      label: v,
                                      selected: v == _variant,
                                      onTap: () => setState(() => _variant = v),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Jumlah', style: AppTextStyles.label),
                            const SizedBox(height: 10),
                            QuantityStepper(
                              value: _qty,
                              onChanged: (v) => setState(() => _qty = v),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(p.headline, style: AppTextStyles.title),
                    const SizedBox(height: 6),
                    Text(
                      p.description,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push(AppRoutes.store(p.storeId)),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              AppIcons.store,
                              size: 24,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.storeName,
                                  style: AppTextStyles.title.copyWith(
                                    fontSize: 15,
                                  ),
                                ),
                                Text(
                                  '${store?.area ?? p.city} · Aktif 5 menit lalu',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push(
                              AppRoutes.chatRoom(p.storeId),
                              extra: ChatArgs(
                                product: p,
                                variant: _variant,
                                quantity: _qty,
                              ),
                            ),
                            child: Text(
                              'Chat Penjual',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (p.reviewQuote.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        p.reviewQuote,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Tambah ke Keranjang',
                      outlined: true,
                      onPressed: closed ? null : _addToCart,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: closed ? 'Toko sedang libur' : 'Beli Sekarang',
                      onPressed: closed ? null : _buyNow,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Foto besar + 2 foto kecil di kanan (yang kedua bertanda "+2").
class _Gallery extends StatelessWidget {
  const _Gallery({required this.product});

  final Product product;

  Widget _tile({double padding = 14}) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: product.imageBg,
      borderRadius: BorderRadius.circular(22),
    ),
    child: SvgPicture.asset(product.image, fit: BoxFit.contain),
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 12.0;
        final big = (c.maxWidth - gap) * 0.68;
        final side = c.maxWidth - gap - big;
        final thumbH = (big - gap) / 2;

        return SizedBox(
          height: big,
          child: Row(
            children: [
              SizedBox(width: big, child: _tile(padding: 20)),
              const SizedBox(width: gap),
              SizedBox(
                width: side,
                child: Column(
                  children: [
                    SizedBox(height: thumbH, width: side, child: _tile()),
                    const SizedBox(height: gap),
                    SizedBox(
                      height: thumbH,
                      width: side,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _tile(),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('+2', style: AppTextStyles.label),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
