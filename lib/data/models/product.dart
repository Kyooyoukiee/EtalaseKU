import 'package:material_ui/material_ui.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.storeId,
    required this.storeName,
    required this.city,
    required this.rating,
    required this.sold,
    required this.image,
    required this.imageBg,
    required this.category,
    this.badge,
    this.variantLabel = 'Varian',
    this.variants = const ['Standar'],
    this.headline = '',
    this.description = '',
    this.reviewCount = 0,
    this.reviewQuote = '',
  });

  final String id;
  final String name;
  final int price;
  final String storeId;
  final String storeName;
  final String city;
  final double rating;
  final int sold;
  final String image; // path SVG di assets/illustrations
  final Color imageBg; // warna latar gambar
  final String category; // Karya, Makanan, Minuman, Fashion
  final String? badge; // "Terlaris", "Promo", "Pre-Order"
  final String variantLabel; // contoh: "Warna", "Ukuran"
  final List<String> variants; // contoh: ["Natural", "Karamel"]
  final String headline; // kalimat singkat di atas deskripsi
  final String description;
  final int reviewCount;
  final String reviewQuote;
}