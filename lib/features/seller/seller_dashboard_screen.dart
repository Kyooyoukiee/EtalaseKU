import 'dart:math' show max;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/pill_fab.dart';
import '../../shared/widgets/status_badge.dart';
import '../profile/profile_controller.dart';
import 'seller_controller.dart';
import 'seller_orders_controller.dart';
import 'seller_chat_controller.dart';

String _pct(int v) => v >= 0 ? '+$v%' : '$v%';

class SellerDashboardScreen extends StatefulWidget {
  const SellerDashboardScreen({super.key});

  @override
  State<SellerDashboardScreen> createState() => _SellerDashboardScreenState();
}

class _SellerDashboardScreenState extends State<SellerDashboardScreen> {
  int _selected = 6; // hari ini

  void _newProduct() {
    sellerController.startDraft();
    context.push(AppRoutes.sellerProductForm);
  }

  List<DateTime> get _days {
    final now = DateTime.now();
    return [for (var i = 6; i >= 0; i--) now.subtract(Duration(days: i))];
  }

  String get _range {
    final d = _days;
    if (d.first.month == d.last.month) {
      return '${d.first.day}–${formatDateShort(d.last)}';
    }
    return '${formatDateShort(d.first)}–${formatDateShort(d.last)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        sellerController,
        profileController,
        sellerOrders,
        sellerChats,
      ]),
      builder: (context, child) {
        final store = sellerController.store;
        if (store == null) return const SizedBox.shrink();
        final stats = sellerOrders.stats;

        const names = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
        final days = _days;
        final labels = [for (final d in days) names[d.weekday % 7]];

        final top =
            ([...sellerController.products]
                  ..sort((a, b) => b.soldWeek.compareTo(a.soldWeek)))
                .where((p) => p.soldWeek > 0)
                .firstOrNull;

        return Stack(
          children: [
            SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MODE PENJUAL',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Text(
                              store.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.h1,
                            ),
                          ],
                        ),
                      ),
                      IconAction(
                        icon: AppIcons.bell,
                        onTap: () => context.push(AppRoutes.notifications),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Semangat berkarya, ${profileController.firstName}!',
                          style: AppTextStyles.h2,
                        ),
                      ),
                      StatusBadge(
                        store.vacationMode ? 'Toko libur' : 'Toko buka',
                        tone: store.vacationMode
                            ? BadgeTone.red
                            : BadgeTone.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: 'Hari ini',
                          amount: stats.todayRevenue,
                          detail:
                              '${stats.todayOrders} pesanan · ${_pct(stats.todayGrowth)}',
                          dark: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Minggu ini',
                          amount: stats.weekRevenue,
                          detail:
                              '${stats.weekOrders} pesanan · ${_pct(stats.weekGrowth)}',
                          dark: false,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Penjualan 7 hari',
                                style: AppTextStyles.title,
                              ),
                            ),
                            Text(_range, style: AppTextStyles.caption),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${labels[_selected]} · ${formatRupiah(stats.daily[_selected])}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _SalesChart(
                          values: stats.daily,
                          labels: labels,
                          selected: _selected,
                          onSelect: (i) => setState(() => _selected = i),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionCard(
                          icon: AppIcons.orders,
                          title: stats.newOrders == 0
                              ? 'Tidak ada pesanan baru'
                              : '${stats.newOrders} pesanan baru',
                          subtitle: stats.newOrders == 0
                              ? 'Semua sudah ditangani'
                              : 'Segera konfirmasi',
                          onTap: () => context.go(AppRoutes.sellerOrders),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ActionCard(
                          icon: AppIcons.chat,
                          title: sellerChats.unreadTotal == 0
                              ? 'Tidak ada pesan baru'
                              : '${sellerChats.unreadTotal} pesan',
                          subtitle: sellerChats.unreadTotal == 0
                              ? 'Semua sudah dibaca'
                              : 'Belum dibaca',
                          onTap: () => context.go(AppRoutes.sellerChat),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Produk paling laris',
                    style: AppTextStyles.h3.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 12),
                  if (top == null)
                    Text(
                      'Belum ada penjualan minggu ini.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  else
                    _TopProduct(product: top),
                ],
              ),
            ),
            Positioned(
              right: 24,
              bottom: 16,
              child: PillFab(label: 'Jual', onTap: _newProduct),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.amount,
    required this.detail,
    required this.dark,
  });

  final String title;
  final int amount;
  final String detail;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Colors.white : AppColors.textPrimary;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: dark ? AppColors.primaryDark : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.body.copyWith(
              color: dark ? Colors.white70 : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(amount),
              style: AppTextStyles.h1.copyWith(fontSize: 24, color: fg),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            style: AppTextStyles.caption.copyWith(
              color: dark ? Colors.white : AppColors.success,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesChart extends StatelessWidget {
  const _SalesChart({
    required this.values,
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<int> values;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  static const _height = 120.0;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.reduce(max);

    return Column(
      children: [
        SizedBox(
          height: _height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(i),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: _height * values[i] / maxValue,
                          decoration: BoxDecoration(
                            color: i == selected
                                ? AppColors.primaryDark
                                : AppColors.primaryTint,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Center(
                  child: Text(
                    labels[i],
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 12,
                      fontWeight: i == selected
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: i == selected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 26, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.title.copyWith(fontSize: 14),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(
              AppIcons.chevronRight,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _TopProduct extends StatelessWidget {
  const _TopProduct({required this.product});

  final SellerProduct product;

  @override
  Widget build(BuildContext context) {
    final p = product;
    final v = visualForCategory(p.mainCategory);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: v.background,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SvgPicture.asset(v.image, fit: BoxFit.contain),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: AppTextStyles.title.copyWith(fontSize: 16),
                    ),
                    if (p.variantSummary.isNotEmpty)
                      Text(p.variantSummary, style: AppTextStyles.caption),
                    const SizedBox(height: 2),
                    Text(
                      formatRupiah(p.price),
                      style: AppTextStyles.price.copyWith(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${p.soldWeek} terjual minggu ini · Stok ${p.stock}',
            style: AppTextStyles.caption.copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }
}
