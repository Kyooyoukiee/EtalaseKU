import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../shared/widgets/bottom_nav_bar.dart';
import '../chat/chat_controller.dart';
import '../orders/order_controller.dart';

/// Kerangka 5 tab utama. Bottom nav tetap di bawah, isi layar berganti.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: ListenableBuilder(
        listenable: Listenable.merge([chatController, orderController]),
        builder: (context, child) => BottomNavBar(
          items: [
            const NavItem(
              icon: AppIcons.home,
              activeIcon: AppIcons.homeActive,
              label: 'Beranda',
            ),
            const NavItem(
              icon: AppIcons.explore,
              activeIcon: AppIcons.exploreActive,
              label: 'Jelajah',
            ),
            NavItem(
              icon: AppIcons.chat,
              activeIcon: AppIcons.chatActive,
              label: 'Pesan',
              hasDot: chatController.unreadTotal > 0,
            ),
            NavItem(
              icon: AppIcons.orders,
              activeIcon: AppIcons.ordersActive,
              label: 'Pesanan',
              hasDot: orderController.activeCount > 0,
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
