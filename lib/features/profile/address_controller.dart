import 'package:flutter/foundation.dart';

import '../../data/dummy/dummy_addresses.dart';
import '../../data/models/address.dart';

/// Daftar alamat tersimpan. Selalu ada satu alamat utama.
class AddressController extends ChangeNotifier {
  final List<Address> _items = List.of(dummyAddresses);
  int _seq = 10;

  List<Address> get items => List.unmodifiable(_items);

  Address get primary =>
      _items.firstWhere((a) => a.isPrimary, orElse: () => _items.first);

  String newId() => 'a${_seq++}';

  /// Menambah alamat baru, atau memperbarui kalau id-nya sudah ada.
  void save(Address address) {
    var a = address;
    if (_items.isEmpty) a = a.copyWith(isPrimary: true);

    if (a.isPrimary) {
      for (var i = 0; i < _items.length; i++) {
        if (_items[i].id != a.id && _items[i].isPrimary) {
          _items[i] = _items[i].copyWith(isPrimary: false);
        }
      }
    }

    final index = _items.indexWhere((x) => x.id == a.id);
    if (index < 0) {
      _items.add(a);
    } else {
      _items[index] = a;
    }
    notifyListeners();
  }

  /// Mengembalikan false kalau ini alamat terakhir (tidak boleh dihapus).
  bool remove(String id) {
    if (_items.length <= 1) return false;
    final removed = _items.firstWhere((a) => a.id == id);
    _items.removeWhere((a) => a.id == id);
    if (removed.isPrimary) _items[0] = _items[0].copyWith(isPrimary: true);
    notifyListeners();
    return true;
  }

  void setPrimary(String id) {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isPrimary: _items[i].id == id);
    }
    notifyListeners();
  }
}

final addressController = AddressController();
