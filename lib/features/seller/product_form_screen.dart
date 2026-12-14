import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/app_chip.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/choice_sheet.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/picker_field.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/step_tag.dart';
import 'seller_controller.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController();
  final _variants = TextEditingController();
  final _desc = TextEditingController();

  String _category = '';
  String _variantLabel = 'Warna';
  int _photos = 0;
  Map<String, int> _variantStock = {};
  final Map<String, String?> _err = {};

  ProductDraft? get _draft => sellerController.draft;

  @override
  void initState() {
    super.initState();
    final d = _draft;
    if (d == null) return;
    final p = d.product;
    _name.text = p.name;
    _price.text = p.price == 0 ? '' : p.price.toString();
    _stock.text = (d.isEdit || p.stock > 0) ? p.stock.toString() : '';
    _variants.text = p.variants.join(', ');
    _desc.text = p.description;
    _category = p.categoryPath;
    _variantLabel = p.variants.isEmpty ? 'Warna' : p.variantLabel;
    _photos = p.photos;
    _variantStock = Map.of(p.variantStock);
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _variants.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _clear(String key) {
    if (_err[key] != null) setState(() => _err[key] = null);
  }

  /// "Natural, Karamel" -> ["Natural", "Karamel"] (tanpa duplikat, maks. 8).
  List<String> _parseVariants(String text) {
    final result = <String>[];
    for (final raw in text.split(',')) {
      final v = raw.trim();
      if (v.isEmpty || v.length > 20) continue;
      if (result.any((e) => e.toLowerCase() == v.toLowerCase())) continue;
      result.add(v);
      if (result.length == 8) break;
    }
    return result;
  }

  int _totalFor(List<String> variants) =>
      variants.fold(0, (sum, v) => sum + (_variantStock[v] ?? 0));

  Future<void> _pickCategory() async {
    final v = await showChoiceSheet(
      context,
      title: 'Kategori produk',
      selected: _category,
      options: [for (final c in productCategories) ChoiceOption(c)],
    );
    if (v != null) {
      setState(() {
        _category = v;
        _err['category'] = null;
      });
    }
  }

  void _next() {
    final d = _draft;
    if (d == null) return;

    final variants = _parseVariants(_variants.text);
    final price = int.tryParse(_price.text) ?? 0;

    setState(() {
      _err['photos'] = _photos < 1 ? 'Tambahkan minimal 1 foto' : null;
      _err['name'] = _name.text.trim().length < 3
          ? 'Nama produk minimal 3 karakter'
          : null;
      _err['category'] = _category.isEmpty ? 'Pilih kategori produk' : null;
      _err['price'] = price < 1000 ? 'Harga minimal Rp1.000' : null;
      _err['stock'] = variants.isEmpty && _stock.text.trim().isEmpty
          ? 'Stok wajib diisi'
          : null;
    });
    if (_err.values.any((e) => e != null)) return;

    final p = d.product
      ..name = _name.text.trim()
      ..categoryPath = _category
      ..price = price
      ..description = _desc.text.trim()
      ..photos = _photos
      ..variantLabel = _variantLabel
      ..variants = variants;

    if (variants.isEmpty) {
      p
        ..variantStock = {}
        ..stock = int.parse(_stock.text);
    } else {
      p
        ..variantStock = {for (final v in variants) v: _variantStock[v] ?? 0}
        ..stock = _totalFor(variants);
    }
    context.push(AppRoutes.sellerProductDetails);
  }

  @override
  Widget build(BuildContext context) {
    final d = _draft;

    if (d == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(
                title: 'Tambah / Edit Produk',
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

    final variants = _parseVariants(_variants.text);
    final visual = visualForCategory(_category.split(' › ').first);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: d.isEdit ? 'Edit Produk' : 'Tambah Produk',
              eyebrow: 'MODE PENJUAL',
              fallbackRoute: AppRoutes.sellerProducts,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const StepTag('1 / 2 · INFORMASI UTAMA'),
                    const SizedBox(height: 14),
                    Text(
                      'Tampilkan sisi terbaik karyamu.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 92,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (var i = 0; i < _photos; i++)
                            _PhotoTile(
                              visual: visual,
                              cover: i == 0,
                              onRemove: () => setState(() => _photos--),
                            ),
                          if (_photos < 5)
                            _AddPhotoTile(
                              // Simulasi: pemilih foto sungguhan dipasang nanti.
                              onTap: () => setState(() {
                                _photos++;
                                _err['photos'] = null;
                              }),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _err['photos'] ??
                          '$_photos/5 foto · Foto pertama menjadi sampul produk.',
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 13,
                        color: _err['photos'] != null ? AppColors.error : null,
                      ),
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      label: 'Nama produk',
                      hint: 'Tas Rajut Pagi',
                      prefixIcon: AppIcons.bag,
                      controller: _name,
                      errorText: _err['name'],
                      onChanged: (_) => _clear('name'),
                    ),
                    const SizedBox(height: 16),
                    PickerField(
                      label: 'Kategori',
                      value: _category,
                      hint: 'Pilih kategori',
                      icon: AppIcons.grid,
                      errorText: _err['category'],
                      onTap: _pickCategory,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Harga (Rp)',
                            hint: '95000',
                            controller: _price,
                            errorText: _err['price'],
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(9),
                            ],
                            onChanged: (_) => _clear('price'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: variants.isEmpty
                              ? AppTextField(
                                  label: 'Stok',
                                  hint: '12',
                                  controller: _stock,
                                  errorText: _err['stock'],
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(5),
                                  ],
                                  onChanged: (_) => _clear('stock'),
                                )
                              : PickerField(
                                  label: 'Stok total',
                                  value: '${_totalFor(variants)}',
                                ),
                        ),
                      ],
                    ),
                    if (variants.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 4),
                        child: Text(
                          'Stok tiap varian diatur di langkah berikutnya.',
                          style: AppTextStyles.caption.copyWith(fontSize: 13),
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text('Varian produk', style: AppTextStyles.label),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final l in variantLabels)
                          AppChip(
                            label: l,
                            selected: _variantLabel == l,
                            onTap: () => setState(() => _variantLabel = l),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AppTextField(
                      hint:
                          '$_variantLabel, pisahkan dengan koma. Contoh: Natural, Karamel',
                      prefixIcon: AppIcons.layers,
                      controller: _variants,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Kosongkan kalau produk tidak punya varian.',
                      style: AppTextStyles.caption.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Deskripsi',
                      hint: 'Ceritakan bahan, ukuran, dan keistimewaan karyamu',
                      controller: _desc,
                      maxLines: 4,
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Lanjut ke Detail Produk',
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.visual,
    required this.cover,
    required this.onRemove,
  });

  final ProductVisual visual;
  final bool cover;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SizedBox(
        width: 88,
        height: 88,
        child: Stack(
          children: [
            Container(
              width: 88,
              height: 88,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: visual.background,
                borderRadius: BorderRadius.circular(18),
              ),
              child: SvgPicture.asset(visual.image, fit: BoxFit.contain),
            ),
            if (cover)
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Sampul',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 4,
              top: 4,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(AppIcons.close, size: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.primaryTint, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(AppIcons.imagePlus, size: 26, color: AppColors.primary),
            const SizedBox(height: 4),
            Text(
              '+ Foto',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primaryDark,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
