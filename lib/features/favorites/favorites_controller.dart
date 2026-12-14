import 'package:flutter/foundation.dart';

/// Produk favorit dan toko yang diikuti. Isi awal mengikuti prototype.
class FavoritesController extends ChangeNotifier {
  final Set<String> _products = {'p1', 'p2', 'p3', 'p4'};
  final Set<String> _stores = {'s1', 's2'};

  List<String> get productIds => List.unmodifiable(_products);
  List<String> get storeIds => List.unmodifiable(_stores);

  bool isProductFav(String id) => _products.contains(id);
  bool isFollowing(String storeId) => _stores.contains(storeId);

  void toggleProduct(String id) {
    if (!_products.remove(id)) _products.add(id);
    notifyListeners();
  }

  void toggleFollow(String storeId) {
    if (!_stores.remove(storeId)) _stores.add(storeId);
    notifyListeners();
  }
}

final favoritesController = FavoritesController();
