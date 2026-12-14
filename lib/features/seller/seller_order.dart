import '../../data/models/order.dart';

enum SellerOrderStatus {
  fresh('Baru'),
  processing('Diproses'),
  ready('Siap diambil'),
  shipped('Dikirim'),
  completed('Selesai'),
  rejected('Ditolak');

  const SellerOrderStatus(this.label);
  final String label;
}

/// Pesanan dilihat dari sisi penjual.
class SellerOrder {
  SellerOrder({
    required this.number,
    required this.buyerName,
    required this.buyerPhone,
    required this.lines,
    required this.delivery,
    required this.payment,
    required this.subtotal,
    required this.shippingFee,
    required this.createdAt,
    required this.fulfillmentInfo,
    this.paymentDetail,
    this.discount = 0,
    this.note = '',
    this.status = SellerOrderStatus.fresh,
    this.paid = false,
    this.hasProof = false,
    this.buyerOrderNumber,
    this.isSample = false,
    this.completedAt,
  });

  final String number; // contoh: NS-024
  final String buyerName;
  final String buyerPhone;
  final List<OrderLine> lines;
  final DeliveryMethod delivery;
  final PaymentMethod payment;
  final String? paymentDetail; // nama bank atau e-wallet
  final int subtotal; // pendapatan penjual dari pesanan ini
  final int shippingFee;
  final int discount;
  final DateTime createdAt;
  final String fulfillmentInfo;
  final String note;
  final String?
  buyerOrderNumber; // terisi kalau pesanan dari pembeli di aplikasi ini
  final bool isSample; // pesanan contoh bawaan

  SellerOrderStatus status;
  bool paid;
  bool hasProof; // bukti transfer sudah diunggah pembeli
  DateTime? completedAt;

  int get total => subtotal + shippingFee - discount;
  bool get isPickup => delivery == DeliveryMethod.pickup;

  /// Transfer bank yang bukti bayarnya perlu dicek penjual.
  bool get needsVerification =>
      payment == PaymentMethod.bank &&
      !paid &&
      status == SellerOrderStatus.fresh;

  bool get isHeld =>
      status == SellerOrderStatus.processing ||
      status == SellerOrderStatus.ready ||
      status == SellerOrderStatus.shipped;

  String get paymentName => switch (payment) {
    PaymentMethod.qris => 'QRIS',
    PaymentMethod.bank => 'Transfer ${paymentDetail ?? 'Bank'}',
    PaymentMethod.ewallet => paymentDetail ?? 'E-Wallet',
    PaymentMethod.cod => 'COD',
    PaymentMethod.payAtPickup => 'Bayar di toko',
  };

  /// Contoh: "QRIS lunas", "Transfer BCA · perlu verifikasi".
  String get paymentSummary {
    switch (payment) {
      case PaymentMethod.cod:
        return 'COD';
      case PaymentMethod.payAtPickup:
        return 'Bayar di toko';
      default:
        if (paid) return '$paymentName lunas';
        return payment == PaymentMethod.bank
            ? '$paymentName · perlu verifikasi'
            : '$paymentName · belum dibayar';
    }
  }
}
