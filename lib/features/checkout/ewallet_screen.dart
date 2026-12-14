import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/countdown_text.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import 'checkout_controller.dart';
import 'widgets/checkout_stepper.dart';
import 'widgets/no_session.dart';

class EwalletScreen extends StatefulWidget {
  const EwalletScreen({super.key});

  @override
  State<EwalletScreen> createState() => _EwalletScreenState();
}

class _EwalletScreenState extends State<EwalletScreen> {
  bool _expired = false;
  bool _loading = false;

  Future<void> _paid() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1)); // simulasi
    if (!mounted) return;
    checkout.placeOrder(paid: true);
    context.go(AppRoutes.checkoutSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final s = checkout.session;
    if (s == null) return const NoCheckoutSession();

    final wallet = s.selectedWallet ?? 'E-Wallet';
    final total = formatRupiah(s.total);
    final steps = [
      'Buka aplikasi $wallet di ponselmu.',
      'Cek permintaan pembayaran dari EtalaseKU.',
      'Periksa nominal $total, lalu konfirmasi dengan PIN.',
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: 'Bayar dengan $wallet'),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 4, 24, 12),
              child: CheckoutStepper(current: 1),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Text(
                            'Total pembayaran',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            total,
                            style: AppTextStyles.price.copyWith(fontSize: 36),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: _expired
                                  ? AppColors.errorSoft
                                  : AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: _expired
                                ? Text(
                                    'Waktu pembayaran habis',
                                    style: AppTextStyles.caption.copyWith(
                                      color: AppColors.error,
                                    ),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Selesaikan dalam ',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                      CountdownText(
                                        duration: const Duration(minutes: 15),
                                        onExpired: () =>
                                            setState(() => _expired = true),
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.primaryDark,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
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
                              const Icon(
                                AppIcons.wallet,
                                size: 24,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Text(wallet, style: AppTextStyles.title),
                            ],
                          ),
                          const SizedBox(height: 14),
                          for (final (i, text) in steps.indexed)
                            Padding(
                              padding: EdgeInsets.only(
                                bottom: i == steps.length - 1 ? 0 : 12,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 26,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${i + 1}',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.primaryDark,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      text,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    InfoBox('Pesanan #${s.number}', icon: AppIcons.shield),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Saya Sudah Bayar',
                isLoading: _loading,
                onPressed: _expired ? null : _paid,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
