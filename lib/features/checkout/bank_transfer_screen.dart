import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_tabs.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/countdown_text.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/upload_box.dart';
import 'checkout_controller.dart';
import 'payment_options.dart';
import 'widgets/checkout_stepper.dart';
import 'widgets/no_session.dart';

class BankTransferScreen extends StatefulWidget {
  const BankTransferScreen({super.key});

  @override
  State<BankTransferScreen> createState() => _BankTransferScreenState();
}

class _BankTransferScreenState extends State<BankTransferScreen> {
  final _deadline = DateTime.now().add(const Duration(hours: 1));
  int _tab = 0;
  bool _uploaded = false;
  bool _expired = false;
  bool _loading = false;

  List<String> _steps(BankInfo bank, String total) => switch (_tab) {
    0 => [
      'Buka aplikasi ${bank.appName}, pilih menu Transfer.',
      'Pilih ${bank.name} Virtual Account, masukkan nomor VA.',
      'Periksa nominal $total, lalu masukkan PIN.',
    ],
    1 => [
      'Masukkan kartu ATM ${bank.name} dan PIN.',
      'Pilih Transaksi Lainnya › Transfer › Virtual Account, masukkan nomor VA.',
      'Periksa nominal $total, lalu konfirmasi.',
    ],
    _ => [
      'Login ke Internet Banking ${bank.name}.',
      'Pilih Transfer ke Virtual Account, masukkan nomor VA.',
      'Periksa nominal $total, lalu verifikasi dengan token.',
    ],
  };

  Future<void> _confirm() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1)); // simulasi
    if (!mounted) return;
    checkout.placeOrder(paid: false); // menunggu verifikasi penjual
    context.go(AppRoutes.checkoutSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final s = checkout.session;
    if (s == null) return const NoCheckoutSession();

    final bank = bankByName(s.selectedBank);
    final total = formatRupiah(s.total);
    final va = '${bank.vaPrefix} 8123 4567 890';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Transfer Bank'),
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
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: AppColors.primaryTint),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                            style: AppTextStyles.price.copyWith(fontSize: 34),
                          ),
                          const SizedBox(height: 8),
                          _expired
                              ? Text(
                                  'Waktu pembayaran habis',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.error,
                                  ),
                                )
                              : Row(
                                  children: [
                                    Text(
                                      'Sisa ',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                    CountdownText(
                                      duration: const Duration(hours: 1),
                                      showHours: true,
                                      onExpired: () =>
                                          setState(() => _expired = true),
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      ' · batas ${formatDateShort(_deadline)}, ${formatTime(_deadline)}',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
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
                                AppIcons.bank,
                                size: 24,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '${bank.name} Virtual Account',
                                style: AppTextStyles.title,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Nomor virtual account',
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  va,
                                  style: AppTextStyles.h2.copyWith(
                                    fontSize: 22,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: va.replaceAll(' ', '')),
                                  );
                                  if (!context.mounted) return;
                                  showMessage(
                                    context,
                                    'Nomor virtual account disalin',
                                  );
                                },
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(
                                    AppIcons.copy,
                                    size: 24,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'a.n. EtalaseKU · ${s.store.name}',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Cara pembayaran', style: AppTextStyles.h3),
                    const SizedBox(height: 8),
                    AppTabs(
                      labels: [
                        bank.appName,
                        'ATM ${bank.name}',
                        'Internet Banking',
                      ],
                      selected: _tab,
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                    const SizedBox(height: 12),
                    for (final (i, text) in _steps(bank, total).indexed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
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
                    const SizedBox(height: 8),
                    UploadBox(
                      label: 'Unggah bukti transfer · JPG / PNG, maks. 5 MB',
                      uploadedLabel: _uploaded
                          ? 'bukti_transfer.jpg terunggah · ketuk untuk ganti'
                          : null,
                      // Simulasi: pemilih file sungguhan dipasang nanti.
                      onTap: () => setState(() => _uploaded = true),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pembayaran diverifikasi setelah bukti diterima.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Konfirmasi Pembayaran',
                isLoading: _loading,
                onPressed: (_uploaded && !_expired) ? _confirm : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
