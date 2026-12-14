import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show Color;

import '../../data/models/product.dart';
import '../../data/models/store.dart';
import 'seller_orders_controller.dart';

/// Toko milik pengguna selalu memakai id ini di seluruh aplikasi.
const sellerStoreId = 's5';

const productCategories = [
  'Karya › Tas & Aksesori',
  'Karya › Dekorasi',
  'Karya › Kerajinan',
  'Makanan › Camilan',
  'Makanan › Makanan berat',
  'Minuman › Kopi',
  'Minuman › Non-kopi',
  'Fashion › Pakaian',
  'Fashion › Aksesori',
  'Lainnya',
];

const variantLabels = ['Warna', 'Ukuran', 'Isi', 'Varian'];

/// Gambar dan warna latar produk, menurut kategori utamanya.
class ProductVisual {
  const ProductVisual(this.image, this.background);

  final String image;
  final Color background;
}

ProductVisual visualForCategory(String category) {
  switch (category) {
    case 'Makanan':
      return const ProductVisual(
        'assets/illustrations/product_brownies.svg',
        Color(0xFFF0E4DB),
      );
    case 'Minuman':
      return const ProductVisual(
        'assets/illustrations/product_coffee.svg',
        Color(0xFFECF3E7),
      );
    case 'Fashion':
      return const ProductVisual(
        'assets/illustrations/product_shirt.svg',
        Color(0xFFE8EDF0),
      );
    default:
      return const ProductVisual(
        'assets/illustrations/product_bag.svg',
        Color(0xFFF7ECDD),
      );
  }
}

/// Pengaturan toko milik pengguna.
class SellerStore {
  SellerStore({
    required this.name,
    required this.address,
    this.description = '',
    this.openTime = '09.00',
    this.closeTime = '17.00',
    this.logoUploaded = false,
    this.pickup = true,
    this.courier = true,
    this.cod = false,
    this.payQris = true,
    this.payBank = true,
    this.payEwallet = true,
    this.payCash = true,
    this.qrisUploaded = false,
    this.vacationMode = false,
  });

  String name;
  String address;
  String description;
  String openTime; // contoh: "09.00"
  String closeTime;
  bool logoUploaded;

  // Metode penerimaan
  bool pickup;
  bool courier;
  bool cod;

  // Pembayaran yang diterima
  bool payQris;
  bool payBank;
  bool payEwallet;
  bool payCash;
  bool qrisUploaded;

  bool vacationMode;

  SellerStore clone() => SellerStore(
    name: name,
    address: address,
    description: description,
    openTime: openTime,
    closeTime: closeTime,
    logoUploaded: logoUploaded,
    pickup: pickup,
    courier: courier,
    cod: cod,
    payQris: payQris,
    payBank: payBank,
    payEwallet: payEwallet,
    payCash: payCash,
    qrisUploaded: qrisUploaded,
    vacationMode: vacationMode,
  );

  /// Mengembalikan pesan kalau pengaturan belum masuk akal, atau null kalau aman.
  String? validate() {
    if (!pickup && !courier && !cod) {
      return 'Pilih minimal satu metode penerimaan.';
    }
    final online = payQris || payBank || payEwallet;
    if (pickup && !online && !payCash) {
      return 'Ambil di tempat butuh minimal satu pembayaran: QRIS, Transfer, E-Wallet, atau Bayar saat ambil.';
    }
    if (courier && !online) {
      return 'Antar kurir butuh pembayaran online (QRIS, Transfer, atau E-Wallet). Aktifkan salah satunya, atau matikan Antar kurir.';
    }
    if (payQris && !qrisUploaded) {
      return 'Unggah kode QRIS tokomu dulu, atau matikan pembayaran QRIS.';
    }
    return null;
  }
}

class SellerProduct {
  SellerProduct({
    required this.id,
    required this.name,
    required this.categoryPath,
    required this.price,
    this.description = '',
    this.variantLabel = 'Varian',
    List<String>? variants,
    Map<String, int>? variantStock,
    this.stock = 0,
    this.weightGram = 250,
    this.packageSize = '',
    this.preOrder = false,
    this.preOrderDays = 3,
    this.active = true,
    this.photos = 0,
    this.views = 0,
    this.soldWeek = 0,
    this.sold = 0,
    this.rating = 0,
    this.reviewCount = 0,
  }) : variants = variants ?? [],
       variantStock = variantStock ?? {};

  final String id;
  String name;
  String categoryPath; // contoh: "Karya › Tas & Aksesori"
  int price;
  String description;
  String variantLabel;
  List<String> variants;
  Map<String, int> variantStock;
  int stock; // total stok (jumlah semua varian)
  int weightGram;
  String packageSize;
  bool preOrder;
  int preOrderDays;
  bool active;
  int photos;
  int views;
  int soldWeek;
  int sold;
  double rating;
  int reviewCount;

  String get mainCategory => categoryPath.split(' › ').first;
  bool get isOutOfStock => stock <= 0;
  bool get isLowStock => stock > 0 && stock <= 5;

  /// Contoh: "Warna: Natural, Karamel"
  String get variantSummary =>
      variants.isEmpty ? '' : '$variantLabel: ${variants.join(', ')}';

  SellerProduct copy() => SellerProduct(
    id: id,
    name: name,
    categoryPath: categoryPath,
    price: price,
    description: description,
    variantLabel: variantLabel,
    variants: List.of(variants),
    variantStock: Map.of(variantStock),
    stock: stock,
    weightGram: weightGram,
    packageSize: packageSize,
    preOrder: preOrder,
    preOrderDays: preOrderDays,
    active: active,
    photos: photos,
    views: views,
    soldWeek: soldWeek,
    sold: sold,
    rating: rating,
    reviewCount: reviewCount,
  );

  /// Bentuk yang dilihat pembeli.
  Product toProduct(String storeName) {
    final v = visualForCategory(mainCategory);
    return Product(
      id: id,
      name: name,
      price: price,
      storeId: sellerStoreId,
      storeName: storeName,
      city: 'Bandung',
      rating: rating,
      sold: sold,
      image: v.image,
      imageBg: v.background,
      category: mainCategory,
      badge: preOrder ? 'Pre-Order' : null,
      variantLabel: variantLabel,
      variants: variants.isEmpty ? const ['Standar'] : List.of(variants),
      headline: 'Tentang produk ini',
      description: description.isEmpty
          ? 'Karya lokal dari $storeName.'
          : description,
      reviewCount: reviewCount,
      reviewQuote: '',
    );
  }
}

/// Produk yang sedang ditambah atau diubah (dipakai lintas 2 langkah form).
class ProductDraft {
  ProductDraft(this.product, {required this.isEdit});

  final SellerProduct product;
  final bool isEdit;
}

class SellerController extends ChangeNotifier {
  SellerStore? store; // null = belum membuka toko
  SellerStore? setup; // toko yang sedang disiapkan di layar Buka Toko
  ProductDraft? draft;

  final List<SellerProduct> _products = [];
  int _seq = 10;

  bool get hasStore => store != null;
  bool ownsStore(String id) => store != null && id == sellerStoreId;
  List<SellerProduct> get products => List.unmodifiable(_products);

  SellerProduct? byId(String id) =>
      _products.where((p) => p.id == id).firstOrNull;

  /// Produk yang tampil untuk pembeli: aktif dan stoknya ada.
  List<Product> get visibleProducts {
    final s = store;
    if (s == null) return const [];
    return [
      for (final p in _products)
        if (p.active && p.stock > 0) p.toProduct(s.name),
    ];
  }

  /// Produk apa pun (termasuk yang nonaktif) dalam bentuk pembeli.
  Product? productForBuyer(String id) {
    final s = store;
    if (s == null) return null;
    return byId(id)?.toProduct(s.name);
  }

  // ---- Buka toko ----

  SellerStore ensureSetup() => setup ??= SellerStore(name: '', address: '');

  void activateStore() {
    final s = setup;
    if (s == null) return;
    store = s;
    setup = null;
    if (_products.isEmpty) _products.addAll(_sample());

    // Pesanan contoh di Pesanan Masuk (sekali saja).
    final bag = byId('sp1');
    final shirt = byId('sp2');
    if (bag != null && shirt != null) {
      sellerOrders.seed(
        bag: bag.toProduct(s.name),
        shirt: shirt.toProduct(s.name),
      );
    }
    notifyListeners();
  }

  /// Menyimpan perubahan dari layar Pengaturan Toko.
  void updateStore(SellerStore updated) {
    store = updated;
    notifyListeners();
  }

  /// Toko dalam bentuk yang dipakai halaman pembeli.
  Store? toStore() {
    final s = store;
    if (s == null) return null;

    final parts = s.address
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    var area = s.address;
    if (parts.length >= 3) {
      final city = parts.last.replaceAll(RegExp(r'\s*\d{5}\s*$'), '');
      area = '${parts[parts.length - 2]}, $city';
    }

    final about = s.description.isEmpty
        ? '${s.name} adalah toko lokal di EtalaseKU.'
        : s.description;

    return Store(
      id: sellerStoreId,
      name: s.name,
      rating: 4.9,
      area: area,
      address: s.address,
      distanceKm: 0.3,
      kind: 'Toko lokal',
      followers: 42,
      headline: s.name,
      tagline: s.description.isEmpty
          ? 'Karya lokal, cerita yang dekat.'
          : s.description,
      about: about,
      hours: '${s.openTime}–${s.closeTime}',
      isOpen: !s.vacationMode,
      offersPickup: s.pickup,
      offersCourier: s.courier,
      offersCod: s.cod,
      acceptsQris: s.payQris,
      acceptsBank: s.payBank,
      acceptsEwallet: s.payEwallet,
      acceptsCash: s.payCash,
      payments: [
        if (s.pickup) 'Ambil di tempat',
        if (s.courier) 'Antar kurir',
        if (s.cod) 'COD',
        if (s.payQris) 'QRIS',
        if (s.payBank) 'Transfer',
        if (s.payEwallet) 'E-Wallet',
      ],
    );
  }

  // ---- Produk ----

  String newProductId() => 'sp${_seq++}';

  void startDraft([SellerProduct? existing]) {
    draft = existing == null
        ? ProductDraft(
            SellerProduct(
              id: newProductId(),
              name: '',
              categoryPath: '',
              price: 0,
            ),
            isEdit: false,
          )
        : ProductDraft(existing.copy(), isEdit: true);
  }

  void saveDraft() {
    final d = draft;
    if (d == null) return;
    final i = _products.indexWhere((p) => p.id == d.product.id);
    if (i < 0) {
      _products.insert(0, d.product);
    } else {
      _products[i] = d.product;
    }
    draft = null;
    notifyListeners();
  }

  void clearDraft() => draft = null;

  void setActive(String id, bool value) {
    final p = byId(id);
    if (p == null) return;
    p.active = value;
    notifyListeners();
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  List<SellerProduct> _sample() => [
    SellerProduct(
      id: 'sp1',
      name: 'Tas Rajut Pagi',
      categoryPath: 'Karya › Tas & Aksesori',
      price: 95000,
      description: 'Tas rajut handmade dari benang katun premium. Ukuran 25 × 22 cm. Dibuat di Bandung dengan penuh perhatian.',
      variantLabel: 'Warna',
      variants: ['Natural', 'Karamel'],
      variantStock: {'Natural': 8, 'Karamel': 4},
      stock: 12,
      weightGram: 250,
      packageSize: '28 × 25 × 5 cm',
      preOrder: true,
      preOrderDays: 3,
      photos: 2,
      views: 120,
      soldWeek: 30,
      sold: 30,
      rating: 4.9,
      reviewCount: 12,
    ),
    SellerProduct(
      id: 'sp2',
      name: 'Kaus Katun Awan',
      categoryPath: 'Fashion › Pakaian',
      price: 89000,
      description: 'Kaus katun adem dengan potongan santai.',
      variantLabel: 'Ukuran',
      variants: ['S', 'M', 'L'],
      variantStock: {'S': 1, 'M': 1, 'L': 0},
      stock: 2,
      weightGram: 200,
      packageSize: '30 × 25 × 3 cm',
      photos: 1,
      views: 64,
      soldWeek: 6,
      sold: 17,
      rating: 4.6,
      reviewCount: 5,
    ),
    SellerProduct(
      id: 'sp3',
      name: 'Tas Rajut Sore',
      categoryPath: 'Karya › Tas & Aksesori',
      price: 90000,
      description: 'Tas rajut handmade. Stok sedang kosong.',
      stock: 0,
      active: false,
      photos: 1,
      views: 40,
      sold: 22,
      rating: 4.8,
      reviewCount: 9,
    ),
  ];
}

final sellerController = SellerController();
