import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/screen_header.dart';

/// Tampil kalau layar checkout dibuka tanpa proses checkout yang berjalan
/// (misalnya setelah aplikasi dimulai ulang).
class NoCheckoutSession extends StatelessWidget {
  const NoCheckoutSession({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(
              title: 'Checkout',
              fallbackRoute: AppRoutes.cart,
            ),
            Expanded(
              child: EmptyState(
                illustration: 'assets/illustrations/empty_cart.svg',
                title: 'Sesi checkout berakhir',
                message: 'Kembali ke keranjang untuk memulai checkout lagi.',
                actionLabel: 'Ke Keranjang',
                onAction: () => context.go(AppRoutes.cart),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
