import 'package:flutter/foundation.dart';

/// Pilihan di layar Pengaturan. Baru disimpan, belum memengaruhi notifikasi.
class SettingsController extends ChangeNotifier {
  bool orderNotif = true;
  bool chatNotif = true;
  bool promoNotif = false;
  String language = 'Indonesia';
  String theme = 'Terang';

  void setOrderNotif(bool v) {
    orderNotif = v;
    notifyListeners();
  }

  void setChatNotif(bool v) {
    chatNotif = v;
    notifyListeners();
  }

  void setPromoNotif(bool v) {
    promoNotif = v;
    notifyListeners();
  }

  void setLanguage(String v) {
    language = v;
    notifyListeners();
  }

  void setTheme(String v) {
    theme = v;
    notifyListeners();
  }
}

final settingsController = SettingsController();
