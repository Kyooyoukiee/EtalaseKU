import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../../features/seller/seller_controller.dart';

const _bag = 'assets/illustrations/product_bag.svg';
const _brownies = 'assets/illustrations/product_brownies.svg';
const _coffee = 'assets/illustrations/product_coffee.svg';
const _shirt = 'assets/illustrations/product_shirt.svg';

const _bgBag = Color(0xFFF7ECDD);
const _bgBrownies = Color(0xFFF0E4DB);
const _bgCoffee = Color(0xFFECF3E7);
const _bgShirt = Color(0xFFE8EDF0);

// Teks bersama per kategori
const _karyaHead = 'Dibuat pelan, dipakai lama.';
const _karyaDesc =
    'Tas rajut handmade dari benang katun. Ukuran 25 × 22 cm, ringan dan cocok menemani harimu.';
const _karyaQuote = '“Rajutannya rapi, warna naturalnya cantik!” — Rani';
const _karyaVariants = ['Natural', 'Karamel'];

const _foodHead = 'Dibuat segar setiap hari.';
const _foodDesc =
    'Dipanggang di dapur rumahan dengan bahan pilihan. Cocok untuk teman ngopi atau oleh-oleh.';
const _foodQuote = '“Lembut banget, manisnya pas. Pasti beli lagi!” — Dewi';
const _foodVariants = ['6 potong', '9 potong'];

const _drinkHead = 'Segar, pas di tiap tegukan.';
const _drinkDesc =
    'Diracik langsung saat dipesan. Manisnya pas, cocok menemani sore harimu.';
const _drinkQuote = '“Gula arennya wangi, kopinya mantap.” — Alya';
const _drinkVariants = ['Reguler', 'Large'];

const _fashionHead = 'Nyaman dipakai seharian.';
const _fashionDesc =
    'Bahan katun adem dan lembut, dengan potongan santai yang mudah dipadukan.';
const _fashionQuote = '“Bahannya adem, ukurannya sesuai.” — Sinta';
const _fashionVariants = ['S', 'M', 'L'];

const dummyProducts = <Product>[
  Product(
    id: 'p1',
    name: 'Tas Rajut Senja',
    price: 85000,
    storeId: 's1',
    storeName: 'Laras Craft',
    city: 'Bandung',
    rating: 4.9,
    sold: 120,
    image: _bag,
    imageBg: _bgBag,
    category: 'Karya',
    badge: 'Terlaris',
    variantLabel: 'Warna',
    variants: _karyaVariants,
    headline: _karyaHead,
    description: _karyaDesc,
    reviewCount: 48,
    reviewQuote: _karyaQuote,
  ),
  Product(
    id: 'p2',
    name: 'Brownies Klasik',
    price: 45000,
    storeId: 's2',
    storeName: 'Dapur Rasa',
    city: 'Bandung',
    rating: 4.8,
    sold: 118,
    image: _brownies,
    imageBg: _bgBrownies,
    category: 'Makanan',
    badge: 'Promo',
    variantLabel: 'Isi',
    variants: _foodVariants,
    headline: _foodHead,
    description: _foodDesc,
    reviewCount: 36,
    reviewQuote: _foodQuote,
  ),
  Product(
    id: 'p3',
    name: 'Es Kopi Gula Aren',
    price: 18000,
    storeId: 's3',
    storeName: 'Kopi Kita',
    city: 'Bandung',
    rating: 4.9,
    sold: 164,
    image: _coffee,
    imageBg: _bgCoffee,
    category: 'Minuman',
    badge: 'Terlaris',
    variantLabel: 'Ukuran',
    variants: _drinkVariants,
    headline: _drinkHead,
    description: _drinkDesc,
    reviewCount: 57,
    reviewQuote: _drinkQuote,
  ),
  Product(
    id: 'p4',
    name: 'Kaus Katun Sage',
    price: 79000,
    storeId: 's4',
    storeName: 'Ruang Pakai',
    city: 'Bandung',
    rating: 4.8,
    sold: 76,
    image: _shirt,
    imageBg: _bgShirt,
    category: 'Fashion',
    badge: 'Pre-Order',
    variantLabel: 'Ukuran',
    variants: _fashionVariants,
    headline: _fashionHead,
    description: _fashionDesc,
    reviewCount: 21,
    reviewQuote: _fashionQuote,
  ),
  Product(
    id: 'p5',
    name: 'Tas Rajut Awan',
    price: 95000,
    storeId: 's1',
    storeName: 'Laras Craft',
    city: 'Bandung',
    rating: 4.9,
    sold: 96,
    image: _bag,
    imageBg: _bgBag,
    category: 'Karya',
    badge: 'Pre-Order',
    variantLabel: 'Warna',
    variants: _karyaVariants,
    headline: _karyaHead,
    description: _karyaDesc,
    reviewCount: 39,
    reviewQuote: _karyaQuote,
  ),
  Product(
    id: 'p6',
    name: 'Brownies Fudgy Kacang',
    price: 52000,
    storeId: 's2',
    storeName: 'Dapur Rasa',
    city: 'Bandung',
    rating: 4.7,
    sold: 84,
    image: _brownies,
    imageBg: _bgBrownies,
    category: 'Makanan',
    variantLabel: 'Isi',
    variants: _foodVariants,
    headline: _foodHead,
    description: _foodDesc,
    reviewCount: 28,
    reviewQuote: _foodQuote,
  ),
  Product(
    id: 'p7',
    name: 'Es Kopi Susu Tetangga',
    price: 22000,
    storeId: 's3',
    storeName: 'Kopi Kita',
    city: 'Bandung',
    rating: 4.8,
    sold: 210,
    image: _coffee,
    imageBg: _bgCoffee,
    category: 'Minuman',
    badge: 'Promo',
    variantLabel: 'Ukuran',
    variants: _drinkVariants,
    headline: _drinkHead,
    description: _drinkDesc,
    reviewCount: 74,
    reviewQuote: _drinkQuote,
  ),
  Product(
    id: 'p8',
    name: 'Kaus Katun Awan',
    price: 89000,
    storeId: 's4',
    storeName: 'Ruang Pakai',
    city: 'Bandung',
    rating: 4.6,
    sold: 45,
    image: _shirt,
    imageBg: _bgShirt,
    category: 'Fashion',
    variantLabel: 'Ukuran',
    variants: _fashionVariants,
    headline: _fashionHead,
    description: _fashionDesc,
    reviewCount: 17,
    reviewQuote: _fashionQuote,
  ),
  Product(
    id: 'p9',
    name: 'Tas Rajut Pagi',
    price: 95000,
    storeId: 's5',
    storeName: 'Nadia Studio',
    city: 'Bandung',
    rating: 4.9,
    sold: 30,
    image: _bag,
    imageBg: _bgBag,
    category: 'Karya',
    variantLabel: 'Warna',
    variants: _karyaVariants,
    headline: _karyaHead,
    description: _karyaDesc,
    reviewCount: 12,
    reviewQuote: _karyaQuote,
  ),
  Product(
    id: 'p10',
    name: 'Kopi Hitam Dingin',
    price: 15000,
    storeId: 's3',
    storeName: 'Kopi Kita',
    city: 'Bandung',
    rating: 4.5,
    sold: 150,
    image: _coffee,
    imageBg: _bgCoffee,
    category: 'Minuman',
    variantLabel: 'Ukuran',
    variants: _drinkVariants,
    headline: _drinkHead,
    description: _drinkDesc,
    reviewCount: 40,
    reviewQuote: _drinkQuote,
  ),
];

/// Semua produk yang tampil untuk pembeli: produk contoh, ditambah produk
/// dari toko yang dibuka di Mode Penjual (produk contoh toko itu disembunyikan).
List<Product> allProducts() => [
  for (final p in dummyProducts)
    if (!sellerController.ownsStore(p.storeId)) p,
  ...sellerController.visibleProducts,
];

Product? productById(String id) =>
    allProducts().where((p) => p.id == id).firstOrNull ??
    sellerController.productForBuyer(id);
