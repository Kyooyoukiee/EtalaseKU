import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/product.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../product_filter.dart';

/// Panel filter yang naik dari bawah. Mengembalikan [ProductFilter] baru
/// kalau pengguna menekan "Tampilkan", atau null kalau ditutup.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial, required this.allProducts});

  final ProductFilter initial;
  final List<Product> allProducts;

  static Future<ProductFilter?> show(
    BuildContext context, {
    required ProductFilter initial,
    required List<Product> allProducts,
  }) {
    return showModalBottomSheet<ProductFilter>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterSheet(initial: initial, allProducts: allProducts),
    );
  }

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  static const _categories = ['Semua', 'Karya', 'Makanan', 'Minuman', 'Fashion', 'Lainnya'];
  static const _payments = ['QRIS', 'Transfer', 'E-Wallet', 'COD', 'Ambil di tempat'];

  late String _category = widget.initial.category;
  late double _rating = widget.initial.minRating;
  late final _minCtrl =
      TextEditingController(text: widget.initial.minPrice?.toString() ?? '');
  late final _maxCtrl =
      TextEditingController(text: widget.initial.maxPrice?.toString() ?? '');

  // Metode pembayaran dan lokasi baru tampilan; belum menyaring apa pun.
  final Set<String> _selectedPayments = {'QRIS'};

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  ProductFilter get _draft => ProductFilter(
        category: _category,
        minPrice: int.tryParse(_minCtrl.text),
        maxPrice: int.tryParse(_maxCtrl.text),
        minRating: _rating,
        query: widget.initial.query,
      );

  int get _count => widget.allProducts.where(_draft.matches).length;

  void _reset() {
    setState(() {
      _category = 'Semua';
      _rating = 0;
      _minCtrl.clear();
      _maxCtrl.clear();
      _selectedPayments
        ..clear()
        ..add('QRIS');
    });
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(text, style: AppTextStyles.title),
      );

  @override
  Widget build(BuildContext context) {
    final count = _count;

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.92),
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 12, 0),
            child: Row(
              children: [
                Expanded(child: Text('Filter produk', style: AppTextStyles.h2)),
                TextButton(
                  onPressed: _reset,
                  child: Text('Reset',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.primaryDark)),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Kategori'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in _categories)
                        AppChip(
                          label: c,
                          selected: _category == c,
                          onTap: () => setState(() => _category = c),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Harga minimum',
                          hint: 'Rp25.000',
                          controller: _minCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppTextField(
                          label: 'Harga maksimum',
                          hint: 'Rp150.000',
                          controller: _maxCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  _label('Penilaian'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      AppChip(
                        label: 'Semua',
                        selected: _rating == 0,
                        onTap: () => setState(() => _rating = 0),
                      ),
                      AppChip(
                        label: '★ 4 ke atas',
                        selected: _rating == 4,
                        onTap: () => setState(() => _rating = 4),
                      ),
                      AppChip(
                        label: '★ 4,5 ke atas',
                        selected: _rating == 4.5,
                        onTap: () => setState(() => _rating = 4.5),
                      ),
                    ],
                  ),
                  _label('Lokasi toko'),
                  Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(AppIcons.pin, size: 22, color: AppColors.textSecondary),
                        const SizedBox(width: 12),
                        Text('Bandung · dalam 5 km',
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  _label('Metode pembayaran'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in _payments)
                        AppChip(
                          label: p,
                          selected: _selectedPayments.contains(p),
                          onTap: () => setState(() {
                            if (!_selectedPayments.remove(p)) _selectedPayments.add(p);
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: PrimaryButton(
              label: count == 0 ? 'Tidak ada produk yang cocok' : 'Tampilkan $count produk',
              onPressed: count == 0 ? null : () => Navigator.pop(context, _draft),
            ),
          ),
        ],
      ),
    );
  }
}