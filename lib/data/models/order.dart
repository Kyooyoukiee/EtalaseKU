import 'product.dart';

enum DeliveryMethod {
  pickup('Ambil di Tempat', 0),
  courier('Antar Kurir', 10000),
  cod('COD', 10000);

  const DeliveryMethod(this.label, this.fee);
  final String label;
  final int fee;
}

enum PaymentMethod {
  qris('QRIS'),
  bank('Transfer Bank'),
  ewallet('E-Wallet'),
  cod('COD (Bayar di Tempat)'),
  payAtPickup('Bayar saat Ambil di Tempat');

  const PaymentMethod(this.label);
  final String label;
}

enum OrderStatus {
  unpaid('Belum Bayar'),
  processing('Diproses'),
  shipped('Dikirim'),
  readyPickup('Siap diambil'),
  completed('Selesai'),
  cancelled('Dibatalkan');

  const OrderStatus(this.label);
  final String label;
}

class OrderLine {
  const OrderLine({
    required this.product,
    required this.variant,
    required this.quantity,
  });

  final Product product;
  final String variant;
  final int quantity;

  int get subtotal => product.price * quantity;
}

class Order {
  Order({
    required this.number,
    required this.storeId,
    required this.storeName,
    required this.lines,
    required this.delivery,
    required this.payment,
    required this.subtotal,
    required this.shippingFee,
    required this.discount,
    required this.createdAt,
    required this.fulfillmentInfo,
    this.paymentDetail,
    this.note = '',
    this.status = OrderStatus.processing,
    this.paid = false,
    this.reviewed = false,
    this.reviewRating,
  });

  final String number; // contoh: EK-241026-018
  final String storeId;
  final String storeName;
  final List<OrderLine> lines;
  final DeliveryMethod delivery;
  final PaymentMethod payment;
  final String? paymentDetail; // nama bank atau e-wallet
  final int subtotal;
  final int shippingFee;
  final int discount;
  final DateTime createdAt;
  final String fulfillmentInfo; // waktu + tempat ambil, atau alamat tujuan
  final String note;
  OrderStatus status;
  bool paid;
  bool reviewed;
  int? reviewRating;

  int get total => subtotal + shippingFee - discount;

  String get paymentName => switch (payment) {
    PaymentMethod.qris => 'QRIS',
    PaymentMethod.bank => 'Transfer ${paymentDetail ?? 'Bank'}',
    PaymentMethod.ewallet => paymentDetail ?? 'E-Wallet',
    PaymentMethod.cod => 'COD',
    PaymentMethod.payAtPickup => 'Bayar di toko',
  };

  /// Teks status pembayaran untuk lencana.
  String get paymentBadge {
    if (paid) return 'Lunas · $paymentName';
    return switch (payment) {
      PaymentMethod.bank || PaymentMethod.ewallet => 'Menunggu verifikasi',
      PaymentMethod.cod => 'Bayar ke kurir',
      PaymentMethod.payAtPickup => 'Bayar di toko',
      PaymentMethod.qris => 'Menunggu pembayaran',
    };
  }
}
