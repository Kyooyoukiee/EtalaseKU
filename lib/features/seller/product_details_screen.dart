import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_switch.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/quantity_stepper.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/step_tag.dart';
import 'seller_controller.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final _weight = TextEditingController();
  final _package = TextEditingController();
  final _days = TextEditingController();
  final Map<String, String?> _err = {};
  bool _loading = false;

  SellerProduct? get _p => sellerController.draft?.product;

  @override
  void initState() {
    super.initState();
    final p = _p;
    if (p == null) return;
    _weight.text = p.weightGram.toString();
    _package.text = p.packageSize;
    _days.text = p.preOrderDays.toString();
  }

  @override
  void dispose() {
    _weight.dispose();
    _package.dispose();
    _days.dispose();
    super.dispose();
  }

  String _stockSummary(SellerProduct p) => p.variants.isEmpty
      ? '${p.stock} pcs'
      : p.variants.map((v) => '$v: ${p.variantStock[v] ?? 0}').join(' · ');

  Future<void> _editStock(SellerProduct p) async {
    final result = await showModalBottomSheet<Map<String, int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _StockSheet(product: p),
    );
    if (result == null) return;
    setState(() {
      if (p.variants.isEmpty) {
        p.stock = result.values.first;
      } else {
        p.variantStock = result;
        p.stock = result.values.fold(0, (a, b) => a + b);
      }
    });
  }

  Future<void> _save(SellerProduct p) async {
    setState(() {
      _err['weight'] = p.weightGram < 1 ? 'Berat produk wajib diisi' : null;
      _err['days'] = p.preOrder && p.preOrderDays < 1
          ? 'Isi waktu proses, minimal 1 hari'
          : null;
    });
    if (_err.values.any((e) => e != null)) return;

    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600)); // simulasi
    if (!mounted) return;
    sellerController.saveDraft();
    showMessage(
      context,
      p.active && p.stock > 0
          ? 'Produk disimpan dan tampil di etalase'
          : 'Produk disimpan',
    );
    context.go(AppRoutes.sellerProducts);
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
    sellerController.clearDraft();
    showMessage(context, 'Produk dihapus');
    context.go(AppRoutes.sellerProducts);
  }

  Widget _card({required List<Widget> children}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = _p;

    if (p == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(
                title: 'Detail Produk',
                eyebrow: 'MODE PENJUAL',
                fallbackRoute: AppRoutes.sellerProducts,
              ),
              Expanded(
                child: EmptyState(
                  illustration: 'assets/illustrations/empty_orders.svg',
                  title: 'Sesi berakhir',
                  message: 'Buka lagi dari halaman Produk Saya ya.',
                  actionLabel: 'Ke Produk Saya',
                  onAction: () => context.go(AppRoutes.sellerProducts),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final isEdit = sellerController.draft?.isEdit ?? false;
    final v = visualForCategory(p.mainCategory);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Detail Produk',
              eyebrow: 'MODE PENJUAL',
              fallbackRoute: AppRoutes.sellerProductForm,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StepTag('2 / 2 · PENGIRIMAN & STATUS'),
                    const SizedBox(height: 14),
                    _card(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: v.background,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: SvgPicture.asset(
                                v.image,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: AppTextStyles.title.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (p.variantSummary.isNotEmpty)
                                    Text(
                                      p.variantSummary,
                                      style: AppTextStyles.caption,
                                    ),
                                  Text(
                                    formatRupiah(p.price),
                                    style: AppTextStyles.price.copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      label: 'Berat produk (gram)',
                      hint: '250',
                      prefixIcon: AppIcons.weight,
                      controller: _weight,
                      errorText: _err['weight'],
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      onChanged: (t) {
                        p.weightGram = int.tryParse(t) ?? 0;
                        if (_err['weight'] != null) {
                          setState(() => _err['weight'] = null);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Ukuran kemasan',
                      hint: '28 × 25 × 5 cm',
                      prefixIcon: AppIcons.box,
                      controller: _package,
                      onChanged: (t) => p.packageSize = t,
                    ),
                    const SizedBox(height: 16),
                    _card(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              AppIcons.calendarClock,
                              size: 24,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pre-order',
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Produk dibuat setelah pesanan diterima',
                                    style: AppTextStyles.caption.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppSwitch(
                              value: p.preOrder,
                              onChanged: (val) =>
                                  setState(() => p.preOrder = val),
                            ),
                          ],
                        ),
                        if (p.preOrder) ...[
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Waktu proses pre-order (hari kerja)',
                            hint: '3',
                            prefixIcon: AppIcons.clock,
                            controller: _days,
                            errorText: _err['days'],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            onChanged: (t) {
                              p.preOrderDays = int.tryParse(t) ?? 0;
                              if (_err['days'] != null) {
                                setState(() => _err['days'] = null);
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    _card(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              AppIcons.eye,
                              size: 24,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Produk aktif',
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Tampilkan di etalase ${sellerController.store?.name ?? 'tokomu'}',
                                    style: AppTextStyles.caption.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AppSwitch(
                              value: p.active,
                              onChanged: (val) =>
                                  setState(() => p.active = val),
                            ),
                          ],
                        ),
                        const Divider(height: 28),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _editStock(p),
                          child: Row(
                            children: [
                              const Icon(
                                AppIcons.layers,
                                size: 24,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.variants.isEmpty
                                          ? 'Stok produk'
                                          : 'Stok per varian',
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      _stockSummary(p),
                                      style: AppTextStyles.caption.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                AppIcons.chevronRight,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (p.active && p.stock == 0) ...[
                      const SizedBox(height: 12),
                      const InfoBox(
                        'Stok masih 0, jadi produk belum tampil untuk pembeli. Tambah stok dulu ya.',
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(
                      'Pastikan foto, harga, dan stok sesuai. Perubahan tidak memengaruhi pesanan berjalan.',
                      style: AppTextStyles.caption.copyWith(fontSize: 13),
                    ),
                    if (isEdit)
                      Center(
                        child: TextButton(
                          onPressed: () => _delete(p),
                          child: Text(
                            'Hapus produk',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: p.active ? 'Simpan & Tampilkan Produk' : 'Simpan Produk',
                isLoading: _loading,
                onPressed: () => _save(p),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Panel atur stok: satu pengatur jumlah untuk tiap varian (atau satu saja
/// kalau produk tidak punya varian).
class _StockSheet extends StatefulWidget {
  const _StockSheet({required this.product});

  final SellerProduct product;

  @override
  State<_StockSheet> createState() => _StockSheetState();
}

class _StockSheetState extends State<_StockSheet> {
  late final Map<String, int> _values = widget.product.variants.isEmpty
      ? {'Stok produk': widget.product.stock}
      : {
          for (final v in widget.product.variants)
            v: widget.product.variantStock[v] ?? 0,
        };

  @override
  Widget build(BuildContext context) {
    final total = _values.values.fold(0, (a, b) => a + b);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.product.variants.isEmpty ? 'Atur stok' : 'Stok per varian',
              style: AppTextStyles.h2,
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final key in _values.keys)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(key, style: AppTextStyles.title),
                            ),
                            QuantityStepper(
                              value: _values[key]!,
                              min: 0,
                              max: 999,
                              onChanged: (n) =>
                                  setState(() => _values[key] = n),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(child: Text('Total stok', style: AppTextStyles.title)),
                Text(
                  '$total',
                  style: AppTextStyles.price.copyWith(fontSize: 20),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Simpan Stok',
              onPressed: () =>
                  Navigator.pop(context, Map<String, int>.of(_values)),
            ),
          ],
        ),
      ),
    );
  }
}
