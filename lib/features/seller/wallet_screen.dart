import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/app_tabs.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import 'seller_controller.dart';
import 'seller_orders_controller.dart';
import 'wallet_controller.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  int _tab = 0;
  int? _month; // kunci bulan: tahun * 100 + bulan

  int _key(DateTime t) => t.year * 100 + t.month;

  String _monthLabel(int key) {
    final year = key ~/ 100;
    final name = formatMonth(DateTime(year, key % 100));
    return year == DateTime.now().year ? name : '$name $year';
  }

  void _showHeld() {
    final held = sellerOrders.heldOrders;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.75,
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Saldo tertahan', style: AppTextStyles.h2),
            const SizedBox(height: 6),
            Text(
              'Dana ini masuk ke saldo tersedia setelah pesanan selesai.',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            if (held.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Tidak ada pesanan yang sedang diproses.',
                  style: AppTextStyles.body,
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final o in held)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '#${o.number} · ${o.buyerName}',
                                    style: AppTextStyles.title.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    o.status.label,
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatRupiah(o.subtotal),
                              style: AppTextStyles.title.copyWith(fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            walletController,
            sellerOrders,
            sellerController,
          ]),
          builder: (context, child) {
            final wallet = walletController;
            final storeName = sellerController.store?.name ?? 'Tokomu';
            final txs = wallet.transactions;

            final months = <int>{for (final t in txs) _key(t.time)}.toList()
              ..sort((a, b) => b.compareTo(a));
            final month = (_month != null && months.contains(_month))
                ? _month!
                : (months.isEmpty ? 0 : months.first);

            final shown = txs.where((t) {
              if (_key(t.time) != month) return false;
              if (_tab == 1) return t.type == TxType.income;
              if (_tab == 2) return t.type == TxType.withdrawal;
              return true;
            }).toList();

            final heldCount = sellerOrders.heldOrders.length;

            return Column(
              children: [
                const ScreenHeader(
                  title: 'Saldo & Penarikan',
                  eyebrow: 'MODE PENJUAL',
                  fallbackRoute: AppRoutes.sellerProfile,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Saldo tersedia · $storeName',
                              style: AppTextStyles.body.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                formatRupiah(wallet.balance),
                                style: AppTextStyles.h1.copyWith(
                                  fontSize: 38,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Pendapatan dari pesanan yang telah selesai',
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: 'Tarik Saldo',
                              icon: AppIcons.arrowUpRight,
                              outlined: true,
                              onPressed: () =>
                                  context.push(AppRoutes.sellerWithdraw),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: _showHeld,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.primaryTint),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                AppIcons.clock,
                                size: 26,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Saldo tertahan',
                                      style: AppTextStyles.title.copyWith(
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      '$heldCount pesanan dalam proses',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                formatRupiah(sellerOrders.heldAmount),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                AppIcons.chevronRight,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Riwayat transaksi',
                              style: AppTextStyles.h3.copyWith(fontSize: 20),
                            ),
                          ),
                          if (months.isNotEmpty)
                            PopupMenuButton<int>(
                              initialValue: month,
                              onSelected: (m) => setState(() => _month = m),
                              itemBuilder: (context) => [
                                for (final m in months)
                                  PopupMenuItem(
                                    value: m,
                                    child: Text(_monthLabel(m)),
                                  ),
                              ],
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _monthLabel(month),
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                  const Icon(
                                    AppIcons.chevronDown,
                                    size: 18,
                                    color: AppColors.primaryDark,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppTabs(
                        labels: const ['Semua', 'Pemasukan', 'Penarikan'],
                        selected: _tab,
                        onChanged: (i) => setState(() => _tab = i),
                      ),
                      const SizedBox(height: 12),
                      if (shown.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            'Belum ada transaksi di sini.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < shown.length; i++) ...[
                                if (i > 0) const Divider(height: 1),
                                _TxTile(tx: shown[i]),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          'Dana tersedia setelah pembeli menyelesaikan pesanan.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.caption.copyWith(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TxTile extends StatelessWidget {
  const _TxTile({required this.tx});

  final WalletTx tx;

  @override
  Widget build(BuildContext context) {
    final income = tx.type == TxType.income;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(
            income ? AppIcons.arrowDownLeft : AppIcons.arrowUpRight,
            size: 22,
            color: AppColors.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: AppTextStyles.title.copyWith(
                    fontSize: 15,
                    color: income
                        ? AppColors.primaryDark
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatDateShort(tx.time)}, ${formatTime(tx.time)} · ${tx.detail}',
                  style: AppTextStyles.caption.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${income ? '+' : '−'}${formatRupiah(tx.amount)}',
            style: AppTextStyles.title.copyWith(
              fontSize: 15,
              color: income ? AppColors.primaryDark : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
