import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/models/product.dart';

/// Bekal yang dibawa saat membuka chat: produk yang sedang dibicarakan
/// dan/atau nomor pesanan terkait.
class ChatArgs {
  const ChatArgs({this.product, this.variant, this.quantity, this.orderNumber});

  final Product? product;
  final String? variant;
  final int? quantity;
  final String? orderNumber;
}

class ChatMessage {
  ChatMessage({
    required this.text,
    required this.fromMe,
    required this.time,
    this.read = true,
  });

  final String text;
  final bool fromMe;
  final DateTime time;
  bool read; // untuk pesan dariku: sudah dibaca penjual atau belum
}

class Conversation {
  Conversation({
    required this.storeId,
    List<ChatMessage>? messages,
    this.unread = 0,
  }) : messages = messages ?? [];

  final String storeId;
  final List<ChatMessage> messages;
  int unread;
}

class ChatController extends ChangeNotifier {
  ChatController() {
    _seed();
  }

  final List<Conversation> _all = [];

  static const _replies = [
    'Terima kasih, pesanmu sudah kami terima ya, Kak 😊',
    'Siap, Kak! Nanti kami kabari lagi ya.',
    'Baik, Kak. Ada lagi yang bisa kami bantu?',
  ];

  /// Hanya percakapan yang sudah ada isinya, yang terbaru di atas.
  List<Conversation> get conversations {
    final list = _all.where((c) => c.messages.isNotEmpty).toList();
    list.sort((a, b) => b.messages.last.time.compareTo(a.messages.last.time));
    return list;
  }

  int get unreadTotal => _all.fold(0, (sum, c) => sum + c.unread);

  /// Mengambil percakapan dengan toko ini, atau membuatnya kalau belum ada.
  Conversation open(String storeId) {
    final existing = _all.where((c) => c.storeId == storeId).firstOrNull;
    if (existing != null) return existing;
    final c = Conversation(storeId: storeId);
    _all.add(c);
    return c;
  }

  void markRead(String storeId) {
    final c = open(storeId);
    if (c.unread == 0) return;
    c.unread = 0;
    notifyListeners();
  }

  void send(String storeId, String text) {
    final c = open(storeId);
    c.messages.add(
      ChatMessage(text: text, fromMe: true, time: DateTime.now(), read: false),
    );
    notifyListeners();

    // Simulasi: penjual membalas setelah sebentar.
    Timer(const Duration(milliseconds: 1600), () {
      for (final m in c.messages) {
        if (m.fromMe) m.read = true;
      }
      c.messages.add(
        ChatMessage(
          text: _replies[c.messages.length % _replies.length],
          fromMe: false,
          time: DateTime.now(),
        ),
      );
      c.unread++;
      notifyListeners();
    });
  }

  void _seed() {
    final now = DateTime.now();
    DateTime at(int daysAgo, int h, int m) =>
        DateTime(now.year, now.month, now.day - daysAgo, h, m);

    _all.addAll([
      Conversation(
        storeId: 's1',
        unread: 2,
        messages: [
          ChatMessage(
            text: 'Halo Kak, Tas Rajut Senja warna natural masih tersedia?',
            fromMe: true,
            time: at(0, 13, 25),
          ),
          ChatMessage(
            text: 'Halo, Kak Nadia! Tersedia ya. Bisa diambil hari ini di toko 😊',
            fromMe: false,
            time: at(0, 13, 26),
          ),
          ChatMessage(
            text: 'Sudah checkout ya, Kak. Nanti saya ambil sekitar jam 16.00.',
            fromMe: true,
            time: at(0, 13, 34),
          ),
          ChatMessage(
            text: 'Siap, pesananmu sudah siap diambil, Kak. Sampai ketemu!',
            fromMe: false,
            time: at(0, 14, 10),
          ),
        ],
      ),
      Conversation(
        storeId: 's2',
        unread: 1,
        messages: [
          ChatMessage(
            text: 'Bisa, kami buatkan untuk besok ya.',
            fromMe: false,
            time: at(1, 16, 20),
          ),
        ],
      ),
      Conversation(
        storeId: 's3',
        messages: [
          ChatMessage(
            text: 'Terima kasih sudah mampir!',
            fromMe: false,
            time: at(2, 10, 5),
          ),
        ],
      ),
      Conversation(
        storeId: 's4',
        messages: [
          ChatMessage(
            text: 'Ukuran M tersedia, Kak.',
            fromMe: false,
            time: at(3, 15, 40),
          ),
        ],
      ),
    ]);
  }
}

final chatController = ChatController();
