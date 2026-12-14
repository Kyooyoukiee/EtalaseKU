import 'package:material_ui/material_ui.dart';
import '../../data/models/product.dart';
import 'product_card.dart';

/// Grid 2 kolom untuk daftar produk, dipakai di dalam CustomScrollView.
/// Tinggi tiap kartu dihitung dari lebar layar supaya tidak overflow.
class SliverProductGrid extends StatelessWidget {
  const SliverProductGrid({super.key, required this.products, this.onTap});

  final List<Product> products;
  final void Function(Product product)? onTap;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;
        final itemWidth = (constraints.crossAxisExtent - spacing) / 2;

        return SliverGrid(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 20,
            mainAxisExtent: itemWidth + 104,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => ProductCard(
              product: products[i],
              onTap: onTap == null ? null : () => onTap!(products[i]),
            ),
            childCount: products.length,
          ),
        );
      },
    );
  }
}