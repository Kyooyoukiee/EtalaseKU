import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/selectable_card.dart';
import 'checkout_controller.dart';
import 'payment_options.dart';
import 'widgets/checkout_stepper.dart';
import 'widgets/no_session.dart';

class PaymentMethodScreen extends StatelessWidget {
  const PaymentMethodScreen({super.key});

  void _next(BuildContext context, CheckoutSession s) {
    final route = switch (s.payment) {
      PaymentMethod.qris => AppRoutes.checkoutQris,
      PaymentMethod.bank => AppRoutes.checkoutBank,
      PaymentMethod.ewallet => AppRoutes.checkoutEwallet,
      PaymentMethod.cod ||
      PaymentMethod.payAtPickup => AppRoutes.checkoutConfirm,
    };
    context.push(route);
  }

  Widget _section(String title, String caption, Widget child) => Padding(
    padding: const EdgeInsets.only(top: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.title),
        const SizedBox(height: 10),
        child,
        const SizedBox(height: 8),
        Text(caption, style: AppTextStyles.caption),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: checkout,
      builder: (context, child) {
        final s = checkout.session;
        if (s == null) return const NoCheckoutSession();

        bool allowed(PaymentMethod m) =>
            CheckoutController.isAvailable(s.store, s.delivery, m);
        final online =
            s.payment == PaymentMethod.qris ||
            s.payment == PaymentMethod.bank ||
            s.payment == PaymentMethod.ewallet;

        Widget card(
          PaymentMethod m,
          IconData icon,
          String title,
          String subtitle,
        ) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: SelectableCard(
            icon: icon,
            title: title,
            subtitle: allowed(m)
                ? subtitle
                : (CheckoutController.isAllowed(s.delivery, m)
                      ? 'Tidak diterima toko ini'
                      : 'Tidak tersedia untuk ${s.delivery.label}'),
            selected: s.payment == m,
            enabled: allowed(m),
            onTap: () => checkout.setPayment(m),
          ),
        );

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const ScreenHeader(title: 'Metode Pembayaran'),
                const Padding(
                  padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
                  child: CheckoutStepper(current: 1),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pilih cara bayar yang nyaman untukmu.',
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        card(
                          PaymentMethod.qris,
                          AppIcons.qrCode,
                          'QRIS',
                          'Scan dari aplikasi bank atau e-wallet mana pun',
                        ),
                        _section(
                          'Transfer Bank',
                          'Transfer ke virtual account · verifikasi otomatis',
                          _ChoiceRow(
                            labels: [for (final b in banks) b.name],
                            icon: AppIcons.bank,
                            enabled: allowed(PaymentMethod.bank),
                            selected: s.payment == PaymentMethod.bank
                                ? s.selectedBank
                                : null,
                            onSelect: (b) => checkout.setPayment(
                              PaymentMethod.bank,
                              bank: b,
                            ),
                          ),
                        ),
                        _section(
                          'E-Wallet',
                          'Bayar langsung dari saldo dompet digitalmu',
                          _ChoiceRow(
                            labels: ewallets,
                            icon: AppIcons.wallet,
                            enabled: allowed(PaymentMethod.ewallet),
                            selected: s.payment == PaymentMethod.ewallet
                                ? s.selectedWallet
                                : null,
                            onSelect: (w) => checkout.setPayment(
                              PaymentMethod.ewallet,
                              wallet: w,
                            ),
                          ),
                        ),
                        card(
                          PaymentMethod.cod,
                          AppIcons.cash,
                          'COD (Bayar di Tempat)',
                          'Bayar tunai saat pesanan diantar kurir',
                        ),
                        card(
                          PaymentMethod.payAtPickup,
                          AppIcons.store,
                          'Bayar saat Ambil di Tempat',
                          'Bayar langsung di toko ketika mengambil pesanan',
                        ),
                        const SizedBox(height: 16),
                        const InfoBox(
                          'Pembayaran aman. Jangan transfer di luar informasi pembayaran EtalaseKU.',
                          icon: AppIcons.shield,
                        ),
                      ],
                    ),
                  ),
                ),
                BottomActionBar(
                  child: PrimaryButton(
                    label: online
                        ? 'Bayar ${formatRupiah(s.total)}'
                        : 'Lanjutkan',
                    onPressed: s.paymentReady ? () => _next(context, s) : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Deretan 4 pilihan kotak (bank atau e-wallet).
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.labels,
    required this.icon,
    required this.enabled,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final IconData icon;
  final bool enabled;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: enabled ? () => onSelect(labels[i]) : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 76,
                  decoration: BoxDecoration(
                    color: selected == labels[i]
                        ? AppColors.primarySoft
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected == labels[i]
                          ? AppColors.primary
                          : AppColors.border,
                      width: selected == labels[i] ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 24, color: AppColors.primary),
                      const SizedBox(height: 6),
                      Text(
                        labels[i],
                        maxLines: 1,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
