import '../../data/models/order.dart';
import '../../shared/widgets/status_badge.dart';

/// Warna lencana untuk tiap status pesanan.
BadgeTone toneFor(OrderStatus s) => switch (s) {
  OrderStatus.readyPickup || OrderStatus.completed => BadgeTone.green,
  OrderStatus.cancelled => BadgeTone.red,
  _ => BadgeTone.orange,
};
