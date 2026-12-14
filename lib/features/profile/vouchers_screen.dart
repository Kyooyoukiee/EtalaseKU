import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';

class VouchersScreen extends StatelessWidget {
  const VouchersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Voucher',
              fallbackRoute: AppRoutes.profile,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.primaryTint),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              AppIcons.voucher,
                              size: 30,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('LOKAL10', style: AppTextStyles.h2),
                                  Text(
                                    'Diskon 10%, maks. Rp10.000',
                                    style: AppTextStyles.caption.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Berlaku hingga 31 Oktober',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 14),
                        PrimaryButton(
                          label: 'Salin kode',
                          icon: AppIcons.copy,
                          outlined: true,
                          onPressed: () async {
                            await Clipboard.setData(
                              const ClipboardData(text: 'LOKAL10'),
                            );
                            if (!context.mounted) return;
                            showMessage(context, 'Kode LOKAL10 disalin');
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const InfoBox(
                    'Masukkan kode saat checkout, di bagian Voucher.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
