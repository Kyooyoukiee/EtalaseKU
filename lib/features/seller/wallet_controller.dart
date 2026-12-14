import 'package:flutter/foundation.dart';

import 'seller_order.dart';

enum TxType { income, withdrawal }

class WalletTx {
  const WalletTx({
    required this.type,
    required this.title,
    required this.detail,
    required this.amount,
    required this.time,
  });

  final TxType type;
  final String title;
  final String detail; // nama pembeli, atau status penarikan
  final int amount; // selalu positif
  final DateTime time;
}

class BankAccount {
  const BankAccount(this.bank, this.number);

  final String bank;
  final String number; // sudah dikelompokkan, contoh "1234 5678 90"
}

/// "1234567890" -> "1234 5678 90"
String groupDigits(String raw) {
  final d = raw.replaceAll(RegExp(r'\D'), '');
  final b = StringBuffer();
  for (var i = 0; i < d.length; i++) {
    if (i > 0 && i % 4 == 0) b.write(' ');
    b.write(d[i]);
  }
  return b.toString();
}

/// Saldo penjual. Bertambah saat pesanan selesai, berkurang saat penarikan.
class WalletController extends ChangeNotifier {
  WalletController() {
    _seed();
  }

  static const minWithdraw = 50000;

  int balance = 1425000;
  BankAccount account = const BankAccount('BCA', '1234 5678 90');
  final List<WalletTx> _txs = [];

  List<WalletTx> get transactions => List.unmodifiable(_txs);

  void addIncome(SellerOrder o) {
    balance += o.subtotal;
    _txs.insert(
      0,
      WalletTx(
        type: TxType.income,
        title: 'Pesanan selesai #${o.number}',
        detail: o.buyerName,
        amount: o.subtotal,
        time: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void withdraw(int amount) {
    balance -= amount;
    _txs.insert(
      0,
      WalletTx(
        type: TxType.withdrawal,
        title: 'Penarikan ke ${account.bank}',
        detail: 'Diproses',
        amount: amount,
        time: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void setAccount(BankAccount a) {
    account = a;
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    DateTime at(int daysAgo, int h, int m) =>
        DateTime(now.year, now.month, now.day - daysAgo, h, m);

    _txs.addAll([
      WalletTx(
        type: TxType.income,
        title: 'Pesanan selesai #NS-021',
        detail: 'Rani Ayu',
        amount: 95000,
        time: at(0, 11, 20),
      ),
      WalletTx(
        type: TxType.income,
        title: 'Pesanan selesai #NS-020',
        detail: 'Dewi Sari',
        amount: 95000,
        time: at(1, 16, 45),
      ),
      WalletTx(
        type: TxType.withdrawal,
        title: 'Penarikan ke BCA',
        detail: 'Berhasil',
        amount: 500000,
        time: at(2, 9, 15),
      ),
      WalletTx(
        type: TxType.income,
        title: 'Pesanan selesai #NS-019',
        detail: 'Alya Rahma',
        amount: 95000,
        time: at(3, 14, 10),
      ),
    ]);
  }
}

final walletController = WalletController();
