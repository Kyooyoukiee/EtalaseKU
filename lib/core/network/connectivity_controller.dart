import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Memantau status internet. Ada juga mode simulasi untuk menguji layar
/// "Koneksi Terputus" tanpa mematikan internet sungguhan.
class ConnectivityController extends ChangeNotifier {
  ConnectivityController() {
    _init();
  }

  bool _realOnline = true;
  bool _simulated = false;
  bool _dismissed = false;
  bool checking = false;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  /// True kalau layar "Koneksi Terputus" harus tampil.
  bool get isOffline => (_simulated || !_realOnline) && !_dismissed;

  bool _isOnline(List<ConnectivityResult> r) =>
      r.any((e) => e != ConnectivityResult.none);

  Future<void> _init() async {
    try {
      _realOnline = _isOnline(await Connectivity().checkConnectivity());
      _sub = Connectivity().onConnectivityChanged.listen(
        _onChanged,
        onError: (Object _) {},
      );
    } catch (_) {
      _realOnline = true; // kalau tidak bisa dicek, anggap tersambung
    }
    notifyListeners();
  }

  void _onChanged(List<ConnectivityResult> r) {
    final online = _isOnline(r);
    if (online == _realOnline) return;
    _realOnline = online;
    _dismissed = false;
    notifyListeners();
  }

  /// Khusus demo: pura-pura koneksi terputus.
  void simulateOffline() {
    _simulated = true;
    _dismissed = false;
    notifyListeners();
  }

  Future<void> retry() async {
    checking = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 800));
    _simulated = false;
    try {
      _realOnline = _isOnline(await Connectivity().checkConnectivity());
    } catch (_) {
      _realOnline = true;
    }
    checking = false;
    if (_realOnline) _dismissed = false;
    notifyListeners();
  }

  /// Pengguna memilih lanjut memakai aplikasi tanpa internet.
  void dismiss() {
    _dismissed = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final connectivityController = ConnectivityController();
