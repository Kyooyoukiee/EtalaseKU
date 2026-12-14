import '../../data/models/product.dart';

enum ProductSort {
  popular('Terpopuler'),
  priceLow('Harga terendah'),
  priceHigh('Harga tertinggi'),
  rating('Rating tertinggi');

  const ProductSort(this.label);
  final String label;
}

/// Kumpulan pilihan filter, plus aturan untuk menyaring dan mengurutkan produk.
class ProductFilter {
  const ProductFilter({
    this.category = 'Semua',
    this.minPrice,
    this.maxPrice,
    this.minRating = 0,
    this.query = '',
  });

  final String category;
  final int? minPrice;
  final int? maxPrice;
  final double minRating;
  final String query;

  /// True kalau ada filter lanjutan (harga atau rating) yang aktif.
  bool get hasAdvanced => minPrice != null || maxPrice != null || minRating > 0;

  ProductFilter copyWith({String? category, String? query}) => ProductFilter(
        category: category ?? this.category,
        minPrice: minPrice,
        maxPrice: maxPrice,
        minRating: minRating,
        query: query ?? this.query,
      );

  bool matches(Product p) {
    if (category != 'Semua' && p.category != category) return false;
    if (minPrice != null && p.price < minPrice!) return false;
    if (maxPrice != null && p.price > maxPrice!) return false;
    if (p.rating < minRating) return false;
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty &&
        !p.name.toLowerCase().contains(q) &&
        !p.storeName.toLowerCase().contains(q)) {
      return false;
    }
    return true;
  }

  List<Product> apply(List<Product> all, ProductSort sort) {
    final list = all.where(matches).toList();
    switch (sort) {
      case ProductSort.popular:
        list.sort((a, b) => b.sold.compareTo(a.sold));
      case ProductSort.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }
}