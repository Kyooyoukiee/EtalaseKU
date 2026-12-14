import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_icons.dart';
import '../../core/network/connectivity_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'bottom_action_bar.dart';
import 'empty_state.dart';
import 'primary_button.dart';

/// Layar penuh "Koneksi Terputus". Layar di bawahnya tetap tersimpan,
/// jadi pengguna kembali ke tempat yang sama setelah tersambung lagi.
class OfflineOverlay extends StatelessWidget {
  const OfflineOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: connectivityController,
      builder: (context, child) => Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Koneksi Terputus',
                    style: AppTextStyles.h3.copyWith(fontSize: 20),
                  ),
                ),
              ),
              const Expanded(
                child: EmptyState(
                  illustration: 'assets/illustrations/offline.svg',
                  title: 'Yah, koneksinya terputus',
                  message: 'Periksa Wi-Fi atau data selulermu, lalu coba lagi. Kami simpan tempatmu di sini.',
                ),
              ),
              BottomActionBar(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PrimaryButton(
                      label: 'Coba Lagi',
                      icon: AppIcons.refresh,
                      isLoading: connectivityController.checking,
                      onPressed: connectivityController.retry,
                    ),
                    TextButton(
                      onPressed: connectivityController.dismiss,
                      child: Text(
                        'Lanjut tanpa internet',
                        style: AppTextStyles.bodyMedium.copyWith(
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
      ),
    );
  }
}
