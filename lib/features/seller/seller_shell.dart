import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import 'seller_chat_controller.dart';
import 'seller_orders_controller.dart';

/// Kerangka 5 tab Mode Penjual.
class SellerShell extends StatelessWidget {
  const SellerShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: ListenableBuilder(
        listenable: Listenable.merge([sellerOrders, sellerChats]),
        builder: (context, child) => BottomNavBar(
          items: [
            const NavItem(
              icon: AppIcons.dashboard,
              activeIcon: AppIcons.dashboard,
              label: 'Dashboard',
            ),
            const NavItem(
              icon: AppIcons.bag,
              activeIcon: AppIcons.bag,
              label: 'Produk',
            ),
            NavItem(
              icon: AppIcons.orders,
              activeIcon: AppIcons.ordersActive,
              label: 'Pesanan',
              hasDot: sellerOrders.newCount > 0,
            ),
            NavItem(
              icon: AppIcons.chat,
              activeIcon: AppIcons.chatActive,
              label: 'Pesan',
              hasDot: sellerChats.unreadTotal > 0,
            ),
            const NavItem(
              icon: AppIcons.profile,
              activeIcon: AppIcons.profileActive,
              label: 'Profil',
            ),
          ],
          currentIndex: navigationShell.currentIndex,
          onTap: (i) => navigationShell.goBranch(
            i,
            initialLocation: i == navigationShell.currentIndex,
          ),
        ),
      ),
    );
  }
}
