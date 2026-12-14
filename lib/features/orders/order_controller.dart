import 'package:flutter/foundation.dart';

import '../../core/utils/formatters.dart';
import '../../data/dummy/dummy_products.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../data/models/order.dart';
import '../seller/seller_orders_controller.dart';

/// Daftar semua pesanan pembeli, berisi beberapa pesanan contoh.
class OrderController extends ChangeNotifier {
  OrderController() {
    _seed();
  }

  final List<Order> _orders = [];
  int _seq = 19; // pesanan baru pertama bernomor 020

  List<Order> get orders => List.unmodifiable(_orders);

  Order? byNumber(String number) =>
      _orders.where((o) => o.number == number).firstOrNull;

  /// Jumlah pesanan yang masih berjalan (untuk titik merah di bottom nav).
  int get activeCount => _orders
      .where(
        (o) =>
            o.status != OrderStatus.completed &&
            o.status != OrderStatus.cancelled,
      )
      .length;

  static String _number(DateTime d, int n) {
    final yy = (d.year % 100).toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return 'EK-$yy$mm$dd-${n.toString().padLeft(3, '0')}';
  }

  String nextNumber(DateTime now) {
    _seq++;
    return _number(now, _seq);
  }

  void add(Order order) {
    _orders.insert(0, order);
    notifyListeners();
  }

  void cancel(Order o) {
    o.status = OrderStatus.cancelled;
    notifyListeners();
  }

  void confirmReceived(Order o) {
    o.status = OrderStatus.completed;
    notifyListeners();
    // Kalau pesanan ini dari tokomu sendiri, saldo penjual ikut bertambah.
    sellerOrders.onBuyerCompleted(o.number);
  }

  /// Dipakai sisi penjual untuk mengubah status pesanan pembeli.
  void setStatus(Order o, OrderStatus status, {bool? paid}) {
    o.status = status;
    if (paid != null) o.paid = paid;
    notifyListeners();
  }

  void markReviewed(Order o, int rating) {
    o.reviewed = true;
    o.reviewRating = rating;
    notifyListeners();
  }

  /// KHUSUS DEMO: memajukan status pesanan. Nanti diganti aksi dari penjual.
  void advance(Order o) {
    switch (o.status) {
      case OrderStatus.unpaid:
        o.paid = true;
        o.status = OrderStatus.processing;
      case OrderStatus.processing:
        o.status = o.delivery == DeliveryMethod.pickup
            ? OrderStatus.readyPickup
            : OrderStatus.shipped;
      default:
        break;
    }
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    DateTime at(int daysAgo, int h, int m) =>
        DateTime(now.year, now.month, now.day - daysAgo, h, m);

    Order make(
      int seq,
      String productId,
      String variant,
      int qty,
      DeliveryMethod delivery,
      PaymentMethod payment,
      OrderStatus status,
      DateTime created, {
      String? detail,
      bool paid = false,
      bool reviewed = false,
      int? rating,
    }) {
      final p = productById(productId)!;
      final store = storeById(p.storeId)!;
      return Order(
        number: _number(created, seq),
        storeId: store.id,
        storeName: store.name,
        lines: [OrderLine(product: p, variant: variant, quantity: qty)],
        delivery: delivery,
        payment: payment,
        paymentDetail: detail,
        subtotal: p.price * qty,
        shippingFee: delivery.fee,
        discount: 0,
        createdAt: created,
        fulfillmentInfo: delivery == DeliveryMethod.pickup
            ? '${formatDate(created)} · 15.00–17.00 · ${store.address}'
            : 'Diantar ke Jl. Melati No. 12, Dago, Coblong, Bandung 40135',
        status: status,
        paid: paid,
        reviewed: reviewed,
        reviewRating: rating,
      );
    }

    _orders.addAll([
      make(
        18,
        'p1',
        'Natural · Ukuran M',
        1,
        DeliveryMethod.pickup,
        PaymentMethod.qris,
        OrderStatus.readyPickup,
        at(0, 13, 30),
        paid: true,
      ),
      make(
        17,
        'p1',
        'Natural · Ukuran M',
        1,
        DeliveryMethod.courier,
        PaymentMethod.qris,
        OrderStatus.shipped,
        at(0, 9, 10),
        paid: true,
      ),
      make(
        16,
        'p2',
        'Original · 6 potong',
        1,
        DeliveryMethod.pickup,
        PaymentMethod.payAtPickup,
        OrderStatus.processing,
        at(0, 10, 0),
      ),
      make(
        15,
        'p3',
        'Reguler',
        2,
        DeliveryMethod.courier,
        PaymentMethod.ewallet,
        OrderStatus.unpaid,
        at(0, 11, 0),
        detail: 'GoPay',
      ),
      make(
        14,
        'p4',
        'M',
        1,
        DeliveryMethod.pickup,
        PaymentMethod.bank,
        OrderStatus.completed,
        at(3, 14, 0),
        detail: 'BCA',
        paid: true,
      ),
      make(
        13,
        'p5',
        'Natural',
        1,
        DeliveryMethod.courier,
        PaymentMethod.qris,
        OrderStatus.completed,
        at(5, 9, 30),
        paid: true,
        reviewed: true,
        rating: 5,
      ),
      make(
        12,
        'p10',
        'Reguler',
        1,
        DeliveryMethod.cod,
        PaymentMethod.cod,
        OrderStatus.cancelled,
        at(6, 16, 0),
      ),
    ]);
    _orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}

final orderController = OrderController();
