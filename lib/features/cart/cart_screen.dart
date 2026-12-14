import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../shared/widgets/app_checkbox.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/screen_header.dart';
import 'cart_controller.dart';
import '../checkout/checkout_controller.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  void _startCheckout(BuildContext context) {
    final selected = cartController.items.where((i) => i.selected).toList();
    final closed = selected
        .map((i) => storeById(i.product.storeId))
        .any((s) => s != null && !s.isOpen);
    if (closed) {
      showMessage(context, 'Toko sedang libur, produknya belum bisa dibeli.');
      return;
    }
    if (checkout.startFromCart(selected)) {
      context.push(AppRoutes.checkout);
    } else {
      showMessage(
        context,
        'Checkout satu toko dalam satu waktu ya. Pilih produk dari satu toko saja.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: cartController,
          builder: (context, child) {
            final cart = cartController;
            final isEmpty = cart.items.isEmpty;

            return Column(
              children: [
                ScreenHeader(
                  title: 'Keranjang',
                  trailing: isEmpty
                      ? null
                      : IconAction(
                          icon: AppIcons.trash,
                          onTap: cart.selectedCount == 0
                              ? () {}
                              : cart.removeSelected,
                        ),
                ),
                if (isEmpty)
                  Expanded(
                    child: EmptyState(
                      illustration: 'assets/illustrations/empty_cart.svg',
                      title: 'Keranjangmu masih kosong',
                      message: 'Ada banyak karya dan rasa lokal yang menunggu. Yuk, temukan favorit pertamamu!',
                      actionLabel: 'Mulai Belanja',
                      onAction: () => context.go(AppRoutes.explore),
                    ),
                  )
                else ...[
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AppCheckbox(
                                value: cart.allSelected,
                                onChanged: cart.setAll,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Pilih semua (${cart.items.length})',
                                  style: AppTextStyles.bodyMedium,
                                ),
                              ),
                              TextButton(
                                onPressed: cart.selectedCount == 0
                                    ? null
                                    : cart.removeSelected,
                                child: Text(
                                  'Hapus',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: cart.selectedCount == 0
                                        ? AppColors.textHint
                                        : AppColors.primaryDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (final entry in cart.byStore.entries)
                            _StoreGroup(storeId: entry.key, items: entry.value),
                          const InfoBox(
                            'Belanja dekat, dukung tetangga. Pilih produk yang ingin kamu checkout.',
                            icon: AppIcons.leaf,
                          ),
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Total · ${cart.selectedCount} produk',
                                style: AppTextStyles.caption,
                              ),
                              Text(
                                formatRupiah(cart.selectedTotal),
                                style: AppTextStyles.price.copyWith(
                                  fontSize: 22,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 170,
                          child: PrimaryButton(
                            label: 'Checkout (${cart.selectedCount})',
                            onPressed: cart.selectedCount == 0
                                ? null
                                : () => _startCheckout(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Kartu satu toko beserta produk-produknya.
class _StoreGroup extends StatelessWidget {
  const _StoreGroup({required this.storeId, required this.items});

  final String storeId;
  final List<CartItem> items;

  @override
  Widget build(BuildContext context) {
    final allSelected = items.every((i) => i.selected);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push(AppRoutes.store(storeId)),
            child: Row(
              children: [
                AppCheckbox(
                  value: allSelected,
                  onChanged: (v) => cartController.setStoreSelected(storeId, v),
                ),
                const SizedBox(width: 12),
                const Icon(AppIcons.store, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    items.first.product.storeName,
                    style: AppTextStyles.title.copyWith(fontSize: 15),
                  ),
                ),
                const Icon(AppIcons.chevronRight, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _ItemTile(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final p = item.product;
    final store = storeById(p.storeId);
    final distance = store == null
        ? ''
        : ' · ${store.distanceKm.toString().replaceAll('.', ',')} km';
    final tag = p.badge == 'Pre-Order'
        ? 'Pre-order · siap besok'
        : 'Bisa ambil di tempat$distance';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 64,
                child: Center(
                  child: AppCheckbox(
                    value: item.selected,
                    onChanged: (v) => cartController.toggle(item, v),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 64,
                height: 64,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.imageBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SvgPicture.asset(p.image, fit: BoxFit.contain),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(fontSize: 15),
                    ),
                    Text(
                      item.variant,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          formatRupiah(p.price),
                          style: AppTextStyles.price.copyWith(fontSize: 15),
                        ),
                        const Spacer(),
                        QuantityStepper(
                          size: 28,
                          value: item.quantity,
                          onChanged: (v) => cartController.setQuantity(item, v),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              tag,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
