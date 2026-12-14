import 'package:flutter/foundation.dart';

import '../../data/dummy/dummy_products.dart';
import '../../data/models/product.dart';

class CartItem {
  CartItem({
    required this.product,
    required this.variant,
    this.quantity = 1,
    this.selected = true,
  });

  final Product product;
  final String variant;
  int quantity;
  bool selected;

  int get subtotal => product.price * quantity;
}

/// Isi keranjang. Layar yang memakainya otomatis ikut berubah
/// lewat ListenableBuilder.
class CartController extends ChangeNotifier {
  CartController();

  /// Isi awal mengikuti prototype.
  factory CartController.demo() {
    final c = CartController();
    c._items.addAll([
      CartItem(product: dummyProducts[0], variant: 'Natural · Ukuran M'),
      CartItem(
        product: dummyProducts[1],
        variant: 'Original · 6 potong',
        selected: false,
      ),
    ]);
    return c;
  }

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  /// Dikelompokkan per toko, urutan sesuai produk pertama yang masuk.
  Map<String, List<CartItem>> get byStore {
    final map = <String, List<CartItem>>{};
    for (final i in _items) {
      map.putIfAbsent(i.product.storeId, () => []).add(i);
    }
    return map;
  }

  bool get allSelected => _items.isNotEmpty && _items.every((i) => i.selected);
  int get selectedCount => _items.where((i) => i.selected).length;
  int get selectedTotal =>
      _items.where((i) => i.selected).fold(0, (sum, i) => sum + i.subtotal);

  void add(Product product, String variant, int quantity) {
    final existing = _items
        .where((i) => i.product.id == product.id && i.variant == variant)
        .firstOrNull;
    if (existing != null) {
      existing.quantity += quantity;
      existing.selected = true;
    } else {
      _items.add(
        CartItem(product: product, variant: variant, quantity: quantity),
      );
    }
    notifyListeners();
  }

  void setQuantity(CartItem item, int quantity) {
    item.quantity = quantity;
    notifyListeners();
  }

  void toggle(CartItem item, bool value) {
    item.selected = value;
    notifyListeners();
  }

  void setStoreSelected(String storeId, bool value) {
    for (final i in _items.where((i) => i.product.storeId == storeId)) {
      i.selected = value;
    }
    notifyListeners();
  }

  void setAll(bool value) {
    for (final i in _items) {
      i.selected = value;
    }
    notifyListeners();
  }

  void removeSelected() {
    _items.removeWhere((i) => i.selected);
    notifyListeners();
  }

  void removeItems(List<CartItem> items) {
    _items.removeWhere(items.contains);
    notifyListeners();
  }
}

/// Satu keranjang untuk seluruh aplikasi.
final cartController = CartController.demo();
