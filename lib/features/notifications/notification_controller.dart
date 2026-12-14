import 'package:flutter/foundation.dart';

import '../../data/models/order.dart';
import '../orders/order_controller.dart';

enum NotificationType { order, payment, chat, promo }

class AppNotification {
  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    this.read = false,
    this.orderNumber,
    this.storeId,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String body;
  final DateTime time;
  bool read;
  final String? orderNumber; // untuk notifikasi pesanan dan pembayaran
  final String? storeId; // untuk notifikasi chat
}

class NotificationController extends ChangeNotifier {
  NotificationController() {
    _seed();
  }

  final List<AppNotification> _items = [];

  List<AppNotification> get items => List.unmodifiable(_items);
  int get unreadCount => _items.where((n) => !n.read).length;

  void markRead(AppNotification n) {
    if (n.read) return;
    n.read = true;
    notifyListeners();
  }

  void markAllRead() {
    for (final n in _items) {
      n.read = true;
    }
    notifyListeners();
  }

  /// Dipanggil saat pembeli selesai membuat pesanan.
  void addOrderCreated(Order o) {
    _items.insert(
      0,
      AppNotification(
        id: 'n-${o.number}',
        type: NotificationType.order,
        title: 'Pesanan dibuat',
        body: '#${o.number} dari ${o.storeName} sudah kami terima.',
        time: DateTime.now(),
        orderNumber: o.number,
      ),
    );
    notifyListeners();
  }

  /// Dipanggil saat penjual mengubah status pesanan pembeli.
  void addOrderUpdate(Order o, String title, String body) {
    _items.insert(
      0,
      AppNotification(
        id: 'n-${o.number}-${_items.length}',
        type: NotificationType.order,
        title: title,
        body: body,
        time: DateTime.now(),
        orderNumber: o.number,
      ),
    );
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    DateTime at(int daysAgo, int h, int m) =>
        DateTime(now.year, now.month, now.day - daysAgo, h, m);
    final ready = orderController.orders
        .where((o) => o.status == OrderStatus.readyPickup)
        .firstOrNull;

    _items.addAll([
      AppNotification(
        id: 'n1',
        type: NotificationType.order,
        title: 'Pesanan siap diambil',
        body: 'Tas Rajut Senja sudah siap di Laras Craft. Ambil hari ini sebelum 17.00.',
        time: at(0, 14, 10),
        orderNumber: ready?.number,
      ),
      AppNotification(
        id: 'n2',
        type: NotificationType.payment,
        title: 'Pembayaran diterima',
        body:
            'Rp85.000 via QRIS untuk #${ready?.number ?? '-'} berhasil dibayar.',
        time: at(0, 13, 32),
        orderNumber: ready?.number,
      ),
      AppNotification(
        id: 'n3',
        type: NotificationType.chat,
        title: 'Pesan baru dari Laras Craft',
        body: '“Siap, pesananmu sudah siap diambil, Kak.”',
        time: at(0, 14, 10),
        storeId: 's1',
      ),
      AppNotification(
        id: 'n4',
        type: NotificationType.promo,
        title: 'Akhir pekan, saatnya belanja lokal!',
        body: 'Pakai LOKAL10 untuk diskon 10%. Maks. Rp10.000, berlaku hingga 31 Oktober.',
        time: at(1, 18, 0),
        read: true,
      ),
    ]);
  }
}

final notificationController = NotificationController();
