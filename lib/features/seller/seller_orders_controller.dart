import 'package:flutter/foundation.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';
import '../../data/models/product.dart';
import '../notifications/notification_controller.dart';
import '../orders/order_controller.dart';
import 'seller_order.dart';
import 'wallet_controller.dart';

/// Ringkasan angka di dashboard.
class SellerStats {
  const SellerStats({
    required this.todayRevenue,
    required this.todayOrders,
    required this.todayGrowth,
    required this.weekRevenue,
    required this.weekOrders,
    required this.weekGrowth,
    required this.daily,
    required this.newOrders,
  });

  final int todayRevenue;
  final int todayOrders;
  final int todayGrowth; // persen dibanding kemarin
  final int weekRevenue;
  final int weekOrders;
  final int weekGrowth; // persen dibanding minggu lalu
  final List<int> daily; // 7 hari, yang terakhir = hari ini
  final int newOrders;
}

/// Semua pesanan masuk ke toko. Setiap aksi penjual ikut mengubah status
/// pesanan di sisi pembeli.
class SellerOrdersController extends ChangeNotifier {
  final List<SellerOrder> _orders = [];
  int _seq = 26; // pesanan baru pertama bernomor NS-027
  bool _seeded = false;

  // Angka dasar (pesanan contoh). Pesanan baru dari pembeli ditambahkan di atasnya.
  static const _baseDaily = [
    180000,
    330000,
    220000,
    480000,
    272000,
    608000,
    760000,
  ];
  static const _baseTodayOrders = 8;
  static const _baseWeekOrders = 30;
  static const _prevWeekRevenue = 2415000;

  List<SellerOrder> get orders => List.unmodifiable(_orders);

  SellerOrder? byNumber(String number) =>
      _orders.where((o) => o.number == number).firstOrNull;

  int get newCount =>
      _orders.where((o) => o.status == SellerOrderStatus.fresh).length;

  List<SellerOrder> get heldOrders => _orders.where((o) => o.isHeld).toList();
  int get heldAmount => heldOrders.fold(0, (sum, o) => sum + o.subtotal);

  SellerStats get stats {
    final daily = List<int>.of(_baseDaily);
    var todayOrders = _baseTodayOrders;
    var weekOrders = _baseWeekOrders;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final o in _orders) {
      if (o.isSample || o.status == SellerOrderStatus.rejected) continue;
      final day = DateTime(
        o.createdAt.year,
        o.createdAt.month,
        o.createdAt.day,
      );
      final ago = today.difference(day).inDays;
      if (ago < 0 || ago > 6) continue;
      daily[6 - ago] += o.subtotal;
      weekOrders++;
      if (ago == 0) todayOrders++;
    }

    int pct(int current, int before) =>
        before == 0 ? 0 : ((current - before) * 100 / before).round();
    final week = daily.fold(0, (a, b) => a + b);

    return SellerStats(
      todayRevenue: daily[6],
      todayOrders: todayOrders,
      todayGrowth: pct(daily[6], daily[5]),
      weekRevenue: week,
      weekOrders: weekOrders,
      weekGrowth: pct(week, _prevWeekRevenue),
      daily: daily,
      newOrders: newCount,
    );
  }

  // ---- Pesanan baru dari pembeli ----

  SellerOrder receive(
    Order b, {
    required String buyerName,
    required String buyerPhone,
  }) {
    _seq++;
    final o = SellerOrder(
      number: 'NS-${_seq.toString().padLeft(3, '0')}',
      buyerName: buyerName,
      buyerPhone: buyerPhone,
      lines: b.lines,
      delivery: b.delivery,
      payment: b.payment,
      paymentDetail: b.paymentDetail,
      subtotal: b.subtotal,
      shippingFee: b.shippingFee,
      discount: b.discount,
      createdAt: b.createdAt,
      fulfillmentInfo: b.fulfillmentInfo,
      note: b.note,
      paid: b.paid,
      hasProof: b.payment == PaymentMethod.bank,
      buyerOrderNumber: b.number,
    );
    _orders.insert(0, o);
    notifyListeners();
    return o;
  }

  // ---- Aksi penjual ----

  void accept(SellerOrder o) {
    if (o.status != SellerOrderStatus.fresh) return;
    o.status = SellerOrderStatus.processing;
    _syncBuyer(
      o,
      OrderStatus.processing,
      title: 'Pesanan diproses',
      text: 'Penjual sedang menyiapkan pesananmu.',
    );
    notifyListeners();
  }

  void confirmPayment(SellerOrder o) {
    if (o.status != SellerOrderStatus.fresh) return;
    o.paid = true;
    o.status = SellerOrderStatus.processing;
    _syncBuyer(
      o,
      OrderStatus.processing,
      paid: true,
      title: 'Pembayaran terverifikasi',
      text: 'Penjual sudah memastikan pembayaranmu. Pesanan sedang disiapkan.',
    );
    notifyListeners();
  }

  void reject(SellerOrder o) {
    if (o.status != SellerOrderStatus.fresh) return;
    o.status = SellerOrderStatus.rejected;
    _syncBuyer(
      o,
      OrderStatus.cancelled,
      title: 'Pesanan dibatalkan penjual',
      text: o.paid
          ? 'Penjual tidak bisa memenuhi pesananmu. Dana dikembalikan.'
          : 'Penjual tidak bisa memenuhi pesananmu.',
    );
    notifyListeners();
  }

  void markReady(SellerOrder o) {
    if (o.status != SellerOrderStatus.processing) return;
    o.status = SellerOrderStatus.ready;
    _syncBuyer(
      o,
      OrderStatus.readyPickup,
      title: 'Pesanan siap diambil',
      text: 'Silakan datang ke toko dan tunjukkan nomor pesananmu.',
    );
    notifyListeners();
  }

  void markShipped(SellerOrder o) {
    if (o.status != SellerOrderStatus.processing) return;
    o.status = SellerOrderStatus.shipped;
    _syncBuyer(
      o,
      OrderStatus.shipped,
      title: 'Pesanan dikirim',
      text: 'Kurir sedang mengantar pesananmu.',
    );
    notifyListeners();
  }

  /// Penjual menandai selesai (pembeli sudah mengambil pesanan).
  void complete(SellerOrder o) => _finish(o, syncBuyer: true);

  /// Dipanggil saat pembeli menekan "Pesanan Diterima".
  void onBuyerCompleted(String buyerOrderNumber) {
    final o = _orders
        .where((x) => x.buyerOrderNumber == buyerOrderNumber)
        .firstOrNull;
    if (o == null) return;
    if (o.status == SellerOrderStatus.completed ||
        o.status == SellerOrderStatus.rejected) {
      return;
    }
    _finish(o, syncBuyer: false);
  }

  void _finish(SellerOrder o, {required bool syncBuyer}) {
    if (o.status == SellerOrderStatus.completed ||
        o.status == SellerOrderStatus.rejected) {
      return;
    }
    o.status = SellerOrderStatus.completed;
    o.paid = true; // COD dan bayar di toko lunas saat serah terima
    o.completedAt = DateTime.now();
    walletController.addIncome(o);
    if (syncBuyer) {
      _syncBuyer(
        o,
        OrderStatus.completed,
        paid: true,
        title: 'Pesanan selesai',
        text: 'Terima kasih sudah berbelanja! Jangan lupa beri ulasan.',
      );
    }
    notifyListeners();
  }

  void _syncBuyer(
    SellerOrder o,
    OrderStatus status, {
    bool? paid,
    required String title,
    required String text,
  }) {
    final n = o.buyerOrderNumber;
    if (n == null) return;
    final b = orderController.byNumber(n);
    if (b == null) return;
    orderController.setStatus(b, status, paid: paid);
    notificationController.addOrderUpdate(b, title, '#$n · $text');
  }

  // ---- Pesanan contoh (sekali saja, saat toko diaktifkan) ----

  void seed({required Product bag, required Product shirt}) {
    if (_seeded) return;
    _seeded = true;

    final now = DateTime.now();
    DateTime at(int daysAgo, int h, int m) =>
        DateTime(now.year, now.month, now.day - daysAgo, h, m);

    SellerOrder make(
      int n,
      String buyer,
      String phone,
      Product product,
      String variant,
      DeliveryMethod delivery,
      PaymentMethod payment,
      SellerOrderStatus status,
      DateTime created, {
      String? detail,
      bool paid = false,
      bool proof = false,
      String note = '',
    }) {
      final line = OrderLine(product: product, variant: variant, quantity: 1);
      return SellerOrder(
        number: 'NS-${n.toString().padLeft(3, '0')}',
        buyerName: buyer,
        buyerPhone: phone,
        lines: [line],
        delivery: delivery,
        payment: payment,
        paymentDetail: detail,
        subtotal: line.subtotal,
        shippingFee: delivery.fee,
        createdAt: created,
        fulfillmentInfo: delivery == DeliveryMethod.pickup
            ? '${formatDate(created)} · 15.00–17.00'
            : 'Diantar ke Jl. Cihampelas No. 7, Bandung',
        note: note,
        status: status,
        paid: paid,
        hasProof: proof,
        isSample: true,
        completedAt: status == SellerOrderStatus.completed ? created : null,
      );
    }

    const pickup = DeliveryMethod.pickup;
    const courier = DeliveryMethod.courier;
    const natural = 'Natural · Ukuran M';

    _orders.addAll([
      make(
        26,
        'Alya Rahma',
        '0821 5555 7788',
        shirt,
        'M',
        courier,
        PaymentMethod.ewallet,
        SellerOrderStatus.fresh,
        at(0, 13, 50),
        detail: 'GoPay',
        paid: true,
      ),
      make(
        25,
        'Rani Ayu',
        '0813 2222 9012',
        bag,
        natural,
        pickup,
        PaymentMethod.bank,
        SellerOrderStatus.fresh,
        at(0, 13, 38),
        detail: 'BCA',
        proof: true,
        note: 'Tolong bungkus untuk hadiah, ya.',
      ),
      make(
        24,
        'Rani Ayu',
        '0813 2222 9012',
        bag,
        natural,
        pickup,
        PaymentMethod.qris,
        SellerOrderStatus.fresh,
        at(0, 13, 20),
        paid: true,
      ),
      make(
        23,
        'Rani Ayu',
        '0813 2222 9012',
        bag,
        natural,
        pickup,
        PaymentMethod.qris,
        SellerOrderStatus.processing,
        at(0, 11, 30),
        paid: true,
      ),
      make(
        22,
        'Dewi Sari',
        '0856 1111 2468',
        bag,
        natural,
        courier,
        PaymentMethod.ewallet,
        SellerOrderStatus.processing,
        at(0, 10, 15),
        detail: 'DANA',
        paid: true,
      ),
      make(
        21,
        'Rani Ayu',
        '0813 2222 9012',
        bag,
        natural,
        pickup,
        PaymentMethod.qris,
        SellerOrderStatus.completed,
        at(0, 9, 0),
        paid: true,
      ),
      make(
        20,
        'Dewi Sari',
        '0856 1111 2468',
        bag,
        natural,
        courier,
        PaymentMethod.qris,
        SellerOrderStatus.completed,
        at(1, 15, 0),
        paid: true,
      ),
      make(
        19,
        'Alya Rahma',
        '0821 5555 7788',
        bag,
        natural,
        pickup,
        PaymentMethod.qris,
        SellerOrderStatus.completed,
        at(3, 13, 0),
        paid: true,
      ),
      make(
        18,
        'Maya Lestari',
        '0877 4040 1212',
        bag,
        natural,
        pickup,
        PaymentMethod.qris,
        SellerOrderStatus.ready,
        at(1, 15, 10),
        paid: true,
      ),
    ]);
    _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }
}

final sellerOrders = SellerOrdersController();
