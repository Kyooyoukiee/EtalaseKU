import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_tabs.dart';
import '../../shared/widgets/choice_sheet.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/pill_fab.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/search_field.dart';
import '../../shared/widgets/status_badge.dart';
import 'seller_controller.dart';

class SellerProductsScreen extends StatefulWidget {
  const SellerProductsScreen({super.key});

  @override
  State<SellerProductsScreen> createState() => _SellerProductsScreenState();
}

class _SellerProductsScreenState extends State<SellerProductsScreen> {
  final _search = TextEditingController();
  int _tab = 0;
  bool _searching = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _new() {
    sellerController.startDraft();
    context.push(AppRoutes.sellerProductForm);
  }

  void _edit(SellerProduct p) {
    sellerController.startDraft(p);
    context.push(AppRoutes.sellerProductForm);
  }

  void _deactivate(SellerProduct p) {
    sellerController.setActive(p.id, false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${p.name} dinonaktifkan'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => sellerController.setActive(p.id, true),
          ),
        ),
      );
  }

  void _activate(SellerProduct p) {
    sellerController.setActive(p.id, true);
    showMessage(
      context,
      p.stock > 0
          ? '${p.name} aktif dan tampil di etalase'
          : '${p.name} aktif, tapi stoknya 0 jadi belum tampil. Tambah stok dulu ya',
    );
  }

  Future<void> _delete(SellerProduct p) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('${p.name} akan dihapus dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    sellerController.deleteProduct(p.id);
    showMessage(context, 'Produk dihapus');
  }

  Future<void> _menu(SellerProduct p) async {
    final toggle = p.active ? 'Nonaktifkan Produk' : 'Aktifkan Produk';
    final choice = await showChoiceSheet(
      context,
      title: p.name,
      selected: '',
      options: [
        const ChoiceOption('Edit Produk'),
        ChoiceOption(toggle),
        const ChoiceOption('Hapus Produk'),
      ],
    );
    if (choice == null || !mounted) return;
    if (choice == 'Edit Produk') {
      _edit(p);
    } else if (choice == toggle) {
      p.active ? _deactivate(p) : _activate(p);
    } else {
      await _delete(p);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sellerController,
      builder: (context, child) {
        final all = sellerController.products;
        final activeCount = all.where((p) => p.active).length;
        final q = _search.text.trim().toLowerCase();

        final shown = all.where((p) {
          if (_tab == 1 && !p.active) return false;
          if (_tab == 2 && p.active) return false;
          return q.isEmpty || p.name.toLowerCase().contains(q);
        }).toList();

        return Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MODE PENJUAL',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Text('Produk Saya', style: AppTextStyles.h1),
                            ],
                          ),
                        ),
                        IconAction(
                          icon: _searching ? AppIcons.close : AppIcons.search,
                          onTap: () => setState(() {
                            _searching = !_searching;
                            if (!_searching) _search.clear();
                          }),
                        ),
                      ],
                    ),
                  ),
                  if (_searching)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                      child: SearchField(
                        controller: _search,
                        hint: 'Cari produkmu',
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                    child: AppTabs(
                      labels: [
                        'Semua (${all.length})',
                        'Aktif ($activeCount)',
                        'Nonaktif (${all.length - activeCount})',
                      ],
                      selected: _tab,
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                  ),
                  Expanded(
                    child: all.isEmpty
                        ? SingleChildScrollView(
                            child: EmptyState(
                              illustration:
                                  'assets/illustrations/empty_orders.svg',
                              title: 'Belum ada produk',
                              message: 'Tambahkan karya pertamamu dan mulai berjualan.',
                              actionLabel: 'Tambah Produk',
                              onAction: _new,
                            ),
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
                            children: [
                              Text(
                                'Kelola karya, stok, dan harga jualmu.',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (shown.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child: Text(
                                    q.isEmpty
                                        ? 'Belum ada produk di tab ini.'
                                        : 'Tidak ada produk yang cocok dengan “${_search.text.trim()}”.',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              for (final p in shown)
                                p.active
                                    ? _ActiveCard(
                                        product: p,
                                        onEdit: () => _edit(p),
                                        onDeactivate: () => _deactivate(p),
                                      )
                                    : _InactiveCard(
                                        product: p,
                                        onMenu: () => _menu(p),
                                      ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 24,
              bottom: 16,
              child: PillFab(label: 'Tambah Produk', onTap: _new),
            ),
          ],
        );
      },
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.product, this.size = 64});

  final SellerProduct product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final v = visualForCategory(product.mainCategory);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: v.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: SvgPicture.asset(v.image, fit: BoxFit.contain),
    );
  }
}

class _ActiveCard extends StatelessWidget {
  const _ActiveCard({
    required this.product,
    required this.onEdit,
    required this.onDeactivate,
  });

  final SellerProduct product;
  final VoidCallback onEdit;
  final VoidCallback onDeactivate;

  @override
  Widget build(BuildContext context) {
    final p = product;

    final StatusBadge badge;
    if (p.isOutOfStock) {
      badge = const StatusBadge('Stok habis', tone: BadgeTone.red);
    } else if (p.isLowStock) {
      badge = StatusBadge('Stok menipis · ${p.stock}');
    } else {
      badge = StatusBadge('Aktif · stok ${p.stock}', tone: BadgeTone.green);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Thumb(product: p),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: AppTextStyles.title.copyWith(fontSize: 16),
                    ),
                    if (p.variantSummary.isNotEmpty)
                      Text(
                        p.variantSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption,
                      ),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(p.price),
                      style: AppTextStyles.price.copyWith(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              badge,
              const Spacer(),
              Text('${p.views} dilihat', style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Edit Produk',
                  icon: AppIcons.edit,
                  outlined: true,
                  onPressed: onEdit,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Nonaktifkan',
                  outlined: true,
                  onPressed: onDeactivate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InactiveCard extends StatelessWidget {
  const _InactiveCard({required this.product, required this.onMenu});

  final SellerProduct product;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final p = product;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Opacity(opacity: 0.6, child: _Thumb(product: p, size: 56)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: AppTextStyles.title.copyWith(fontSize: 16)),
                const SizedBox(height: 6),
                StatusBadge(
                  p.isOutOfStock ? 'Nonaktif · stok habis' : 'Nonaktif',
                  tone: BadgeTone.red,
                ),
              ],
            ),
          ),
          IconAction(icon: AppIcons.more, onTap: onMenu),
        ],
      ),
    );
  }
}
