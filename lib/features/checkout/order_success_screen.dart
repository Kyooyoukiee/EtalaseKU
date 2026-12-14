import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/order_line_tile.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/status_badge.dart';
import 'checkout_controller.dart';
import 'widgets/checkout_stepper.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final order = checkout.lastOrder;

    if (order == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: PrimaryButton(
                label: 'Kembali ke Beranda',
                onPressed: () => context.go(AppRoutes.home),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pesanan Berhasil', style: AppTextStyles.h2),
              const SizedBox(height: 16),
              const CheckoutStepper(current: 2),
              const SizedBox(height: 8),
              Center(
                child: SvgPicture.asset(
                  'assets/illustrations/order_success.svg',
                  height: 170,
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Yeay, pesanan berhasil!',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h1.copyWith(fontSize: 26),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Terima kasih sudah mendukung karya lokal. ${order.storeName} sedang menyiapkan pesananmu.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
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
                        Expanded(
                          child: Text(
                            '#${order.number}',
                            style: AppTextStyles.caption,
                          ),
                        ),
                        StatusBadge(
                          order.paymentBadge,
                          tone: order.paid ? BadgeTone.green : BadgeTone.orange,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final line in order.lines) ...[
                      OrderLineTile(line: line),
                      const SizedBox(height: 10),
                    ],
                    const Divider(height: 24),
                    Text(
                      'Total ${formatRupiah(order.total)} · ${order.delivery.label}',
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(order.fulfillmentInfo, style: AppTextStyles.caption),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Lihat Pesanan',
                onPressed: () => context.go(AppRoutes.orders),
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Kembali ke Beranda',
                outlined: true,
                onPressed: () => context.go(AppRoutes.home),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
