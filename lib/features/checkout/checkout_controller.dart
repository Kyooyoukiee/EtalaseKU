import 'package:flutter/foundation.dart';

import '../../core/utils/formatters.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../data/models/address.dart';
import '../../data/models/order.dart';
import '../../data/models/product.dart';
import '../../data/models/store.dart';
import '../cart/cart_controller.dart';
import '../notifications/notification_controller.dart';
import '../orders/order_controller.dart';
import '../profile/address_controller.dart';
import '../profile/profile_controller.dart';
import '../seller/seller_controller.dart';
import '../seller/seller_orders_controller.dart';

/// Aturan voucher: LOKAL10 = diskon 10%, maksimal Rp10.000.
class Voucher {
  Voucher._();

  static const code = 'LOKAL10';

  static bool isValid(String input) => input.trim().toUpperCase() == code;

  static int discountFor(String? applied, int subtotal) {
    if (applied == null) return 0;
    final d = (subtotal * 0.10).round();
    return d > 10000 ? 10000 : d;
  }
}

/// Satu proses checkout yang sedang berjalan.
class CheckoutSession {
  CheckoutSession({
    required this.number,
    required this.store,
    required this.address,
    required this.lines,
    this.cartItems = const [],
  });

  final String number;
  final Store store;
  Address address;
  final List<OrderLine> lines;
  final List<CartItem>
  cartItems; // item keranjang yang dihapus setelah pesanan jadi

  DeliveryMethod delivery = DeliveryMethod.pickup;
  PaymentMethod payment = PaymentMethod.qris;
  String? selectedBank;
  String? selectedWallet;
  String note = '';
  String? voucherCode;

  int get subtotal => lines.fold(0, (sum, l) => sum + l.subtotal);
  int get shippingFee => delivery.fee;
  int get discount => Voucher.discountFor(voucherCode, subtotal);
  int get total => subtotal + shippingFee - discount;

  String? get paymentDetail => switch (payment) {
    PaymentMethod.bank => selectedBank,
    PaymentMethod.ewallet => selectedWallet,
    _ => null,
  };

  bool get paymentReady => switch (payment) {
    PaymentMethod.bank => selectedBank != null,
    PaymentMethod.ewallet => selectedWallet != null,
    _ => true,
  };

  /// Pengambilan: hari ini kalau belum jam 15.00, kalau sudah maka besok.
  String get pickupSlot {
    final now = DateTime.now();
    final day = now.hour < 15 ? now : now.add(const Duration(days: 1));
    return '${formatDate(day)} · 15.00–17.00';
  }

  String get fulfillmentInfo => delivery == DeliveryMethod.pickup
      ? '$pickupSlot · ${store.address}'
      : 'Diantar ke ${address.fullAddress}';
}

class CheckoutController extends ChangeNotifier {
  CheckoutSession? session;
  Order? lastOrder;

  /// Metode bayar apa yang boleh dipakai untuk tiap cara terima.
  static bool isAllowed(DeliveryMethod d, PaymentMethod m) => switch (d) {
    DeliveryMethod.pickup => m != PaymentMethod.cod,
    DeliveryMethod.courier =>
      m == PaymentMethod.qris ||
          m == PaymentMethod.bank ||
          m == PaymentMethod.ewallet,
    DeliveryMethod.cod => m == PaymentMethod.cod,
  };

  /// Cara terima yang ditawarkan toko.
  static List<DeliveryMethod> offeredDeliveries(Store s) => [
    if (s.offersPickup) DeliveryMethod.pickup,
    if (s.offersCourier) DeliveryMethod.courier,
    if (s.offersCod) DeliveryMethod.cod,
  ];

  /// Apakah toko menerima metode bayar ini.
  static bool storeAccepts(Store s, PaymentMethod m) => switch (m) {
    PaymentMethod.qris => s.acceptsQris,
    PaymentMethod.bank => s.acceptsBank,
    PaymentMethod.ewallet => s.acceptsEwallet,
    PaymentMethod.payAtPickup => s.acceptsCash,
    PaymentMethod.cod => true, // dibatasi lewat cara terima COD
  };

  static bool isAvailable(Store s, DeliveryMethod d, PaymentMethod m) =>
      isAllowed(d, m) && storeAccepts(s, m);

  static PaymentMethod _bestPayment(Store s, DeliveryMethod d) {
    if (d == DeliveryMethod.cod) return PaymentMethod.cod;
    for (final m in const [
      PaymentMethod.qris,
      PaymentMethod.bank,
      PaymentMethod.ewallet,
      PaymentMethod.payAtPickup,
    ]) {
      if (isAvailable(s, d, m)) return m;
    }
    return PaymentMethod.qris;
  }

  void _begin(Store store, List<OrderLine> lines, List<CartItem> cartItems) {
    final s = CheckoutSession(
      number: orderController.nextNumber(DateTime.now()),
      store: store,
      address: addressController.primary,
      lines: lines,
      cartItems: cartItems,
    );
    s.delivery = offeredDeliveries(store).firstOrNull ?? DeliveryMethod.pickup;
    s.payment = _bestPayment(store, s.delivery);
    session = s;
    notifyListeners();
  }

  /// Mulai dari keranjang. Gagal kalau produknya dari lebih dari satu toko.
  bool startFromCart(List<CartItem> items) {
    if (items.isEmpty) return false;
    if (items.map((i) => i.product.storeId).toSet().length > 1) return false;
    final store = storeById(items.first.product.storeId);
    if (store == null) return false;

    _begin(store, [
      for (final i in items)
        OrderLine(product: i.product, variant: i.variant, quantity: i.quantity),
    ], items);
    return true;
  }

  /// Mulai langsung dari tombol "Beli Sekarang" (tanpa lewat keranjang).
  bool startDirect(Product product, String variant, int quantity) {
    final store = storeById(product.storeId);
    if (store == null) return false;

    _begin(store, [
      OrderLine(product: product, variant: variant, quantity: quantity),
    ], const []);
    return true;
  }

  void setAddress(Address a) {
    session?.address = a;
    notifyListeners();
  }

  void setDelivery(DeliveryMethod d) {
    final s = session;
    if (s == null) return;
    s.delivery = d;
    if (!isAvailable(s.store, d, s.payment)) {
      s.payment = _bestPayment(s.store, d);
      s.selectedBank = null;
      s.selectedWallet = null;
    }
    notifyListeners();
  }

  void setPayment(PaymentMethod method, {String? bank, String? wallet}) {
    final s = session;
    if (s == null) return;
    s.payment = method;
    s.selectedBank = method == PaymentMethod.bank ? bank : null;
    s.selectedWallet = method == PaymentMethod.ewallet ? wallet : null;
    notifyListeners();
  }

  void setVoucher(String? code) {
    session?.voucherCode = code;
    notifyListeners();
  }

  /// Membuat pesanan dari sesi yang sedang berjalan.
  /// [paid] = true kalau pembayaran sudah dilakukan (QRIS, e-wallet).
  Order placeOrder({required bool paid}) {
    final s = session!;
    final order = Order(
      number: s.number,
      storeId: s.store.id,
      storeName: s.store.name,
      lines: s.lines,
      delivery: s.delivery,
      payment: s.payment,
      paymentDetail: s.paymentDetail,
      subtotal: s.subtotal,
      shippingFee: s.shippingFee,
      discount: s.discount,
      createdAt: DateTime.now(),
      fulfillmentInfo: s.fulfillmentInfo,
      note: s.note.trim(),
      paid: paid,
      status:
          (paid ||
              s.payment == PaymentMethod.cod ||
              s.payment == PaymentMethod.payAtPickup)
          ? OrderStatus.processing
          : OrderStatus.unpaid,
    );
    orderController.add(order);
    notificationController.addOrderCreated(order);

    // Kalau belinya dari tokomu sendiri, pesanan masuk ke Pesanan Masuk.
    if (sellerController.ownsStore(order.storeId)) {
      sellerOrders.receive(
        order,
        buyerName: profileController.name,
        buyerPhone: profileController.phone,
      );
    }

    cartController.removeItems(s.cartItems);
    lastOrder = order;
    session = null;
    notifyListeners();
    return order;
  }
}

final checkout = CheckoutController();
