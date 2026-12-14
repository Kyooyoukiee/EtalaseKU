import 'dart:async';

import 'package:flutter/foundation.dart';

import '../chat/chat_controller.dart';

/// Percakapan dengan satu pembeli. Di sini ChatMessage.fromMe = true
/// berarti pesan dari penjual (kamu).
class SellerConversation {
  SellerConversation({
    required this.id,
    required this.buyerName,
    required this.buyerPhone,
    List<ChatMessage>? messages,
    this.unread = 0,
  }) : messages = messages ?? [];

  final String id;
  final String buyerName;
  final String buyerPhone;
  final List<ChatMessage> messages;
  int unread;
}

/// "0813 2222 9012" -> "b081322229012"
String buyerChatId(String phone) => 'b${phone.replaceAll(RegExp(r'\D'), '')}';

class SellerChatController extends ChangeNotifier {
  SellerChatController() {
    _seed();
  }

  final List<SellerConversation> _all = [];

  static const _replies = [
    'Baik Kak, terima kasih ya 🙏',
    'Siap Kak, saya tunggu kabarnya.',
    'Oke Kak, ditunggu ya!',
  ];

  /// Hanya percakapan yang sudah ada isinya, yang terbaru di atas.
  List<SellerConversation> get conversations {
    final list = _all.where((c) => c.messages.isNotEmpty).toList();
    list.sort((a, b) => b.messages.last.time.compareTo(a.messages.last.time));
    return list;
  }

  int get unreadTotal => _all.fold(0, (sum, c) => sum + c.unread);

  SellerConversation? byId(String id) =>
      _all.where((c) => c.id == id).firstOrNull;

  /// Mengambil percakapan dengan pembeli ini, atau membuatnya kalau belum ada.
  SellerConversation openFor({
    required String buyerName,
    required String buyerPhone,
  }) {
    final id = buyerChatId(buyerPhone);
    final existing = byId(id);
    if (existing != null) return existing;
    final c = SellerConversation(
      id: id,
      buyerName: buyerName,
      buyerPhone: buyerPhone,
    );
    _all.add(c);
    return c;
  }

  void markRead(String id) {
    final c = byId(id);
    if (c == null || c.unread == 0) return;
    c.unread = 0;
    notifyListeners();
  }

  void send(String id, String text) {
    final c = byId(id);
    if (c == null) return;
    c.messages.add(
      ChatMessage(text: text, fromMe: true, time: DateTime.now(), read: false),
    );
    notifyListeners();

    // Simulasi: pembeli membalas setelah sebentar.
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
      SellerConversation(
        id: buyerChatId('0813 2222 9012'),
        buyerName: 'Rani Ayu',
        buyerPhone: '0813 2222 9012',
        unread: 1,
        messages: [
          ChatMessage(
            text: 'Halo Kak, Tas Rajut Pagi warna natural masih ada?',
            fromMe: false,
            time: at(0, 13, 15),
          ),
          ChatMessage(
            text: 'Halo Kak Rani, tersedia ya 😊 Mau diambil atau dikirim?',
            fromMe: true,
            time: at(0, 13, 18),
          ),
          ChatMessage(
            text: 'Saya ambil di toko ya Kak. Boleh dibungkus kado?',
            fromMe: false,
            time: at(0, 13, 36),
          ),
        ],
      ),
      SellerConversation(
        id: buyerChatId('0856 1111 2468'),
        buyerName: 'Dewi Sari',
        buyerPhone: '0856 1111 2468',
        unread: 1,
        messages: [
          ChatMessage(
            text: 'Kak, pesanan saya sudah dikirim belum ya?',
            fromMe: false,
            time: at(0, 10, 30),
          ),
        ],
      ),
      SellerConversation(
        id: buyerChatId('0821 5555 7788'),
        buyerName: 'Alya Rahma',
        buyerPhone: '0821 5555 7788',
        messages: [
          ChatMessage(
            text: 'Terima kasih Kak, barangnya sudah sampai 🙏',
            fromMe: false,
            time: at(1, 16, 0),
          ),
          ChatMessage(
            text: 'Sama-sama Kak, ditunggu pesanan berikutnya ya!',
            fromMe: true,
            time: at(1, 16, 5),
          ),
        ],
      ),
    ]);
  }
}

final sellerChats = SellerChatController();
