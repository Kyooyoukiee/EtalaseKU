import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/address.dart';
import '../../shared/widgets/bottom_action_bar.dart';
import '../../shared/widgets/info_box.dart';
import '../../shared/widgets/primary_button.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/status_badge.dart';
import '../checkout/checkout_controller.dart';
import 'address_controller.dart';

/// Daftar alamat. Kalau [pickMode] = true (dibuka dari checkout),
/// mengetuk sebuah alamat langsung memilihnya.
class AddressListScreen extends StatelessWidget {
  const AddressListScreen({super.key, this.pickMode = false});

  final bool pickMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: addressController,
          builder: (context, child) {
            final items = [...addressController.items]
              ..sort(
                (a, b) =>
                    a.isPrimary == b.isPrimary ? 0 : (a.isPrimary ? -1 : 1),
              );
            final selectedId = pickMode ? checkout.session?.address.id : null;

            return Column(
              children: [
                ScreenHeader(
                  title: pickMode ? 'Pilih Alamat' : 'Alamat Tersimpan',
                  fallbackRoute: AppRoutes.profile,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      Text(
                        'Pilih alamat agar belanja lebih mudah.',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      for (final a in items)
                        _AddressCard(
                          address: a,
                          pickMode: pickMode,
                          selected: a.id == selectedId,
                        ),
                      const InfoBox(
                        'Alamat hanya dibagikan kepada penjual dan kurir untuk mengirim pesananmu.',
                        icon: AppIcons.shield,
                      ),
                    ],
                  ),
                ),
                BottomActionBar(
                  child: PrimaryButton(
                    label: 'Tambah Alamat Baru',
                    icon: AppIcons.plus,
                    onPressed: () => context.push(AppRoutes.addressForm),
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

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.pickMode,
    required this.selected,
  });

  final Address address;
  final bool pickMode;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final a = address;
    final isOffice = a.label.toLowerCase() == 'kantor';

    return GestureDetector(
      onTap: () {
        if (pickMode) {
          checkout.setAddress(a);
          context.pop();
        } else {
          context.push(AppRoutes.addressForm, extra: a);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(a.label, style: AppTextStyles.h3)),
                if (a.isPrimary) const StatusBadge('Utama'),
                if (selected) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    AppIcons.checkCircle,
                    size: 22,
                    color: AppColors.primary,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${a.recipient} · ${a.phone}',
              style: AppTextStyles.title.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              a.fullAddress,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            if (a.landmark.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                a.landmark,
                style: AppTextStyles.caption.copyWith(fontSize: 13),
              ),
            ],
            const Divider(height: 28),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: a.isPrimary
                        ? null
                        : () => addressController.setPrimary(a.id),
                    child: Row(
                      children: [
                        Icon(
                          a.isPrimary
                              ? AppIcons.pin
                              : (isOffice ? AppIcons.building : AppIcons.pin),
                          size: 22,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            a.isPrimary
                                ? 'Pin lokasi sudah sesuai'
                                : 'Jadikan alamat utama',
                            style: AppTextStyles.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.push(AppRoutes.addressForm, extra: a),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        Text(
                          'Ubah',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
