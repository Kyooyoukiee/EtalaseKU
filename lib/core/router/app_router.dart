import 'package:go_router/go_router.dart';

import '../../data/models/address.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/otp_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/chat/chat_controller.dart';
import '../../features/chat/chat_list_screen.dart';
import '../../features/chat/chat_room_screen.dart';
import '../../features/checkout/bank_transfer_screen.dart';
import '../../features/checkout/checkout_screen.dart';
import '../../features/checkout/confirm_order_screen.dart';
import '../../features/checkout/ewallet_screen.dart';
import '../../features/checkout/order_success_screen.dart';
import '../../features/checkout/payment_method_screen.dart';
import '../../features/checkout/qris_screen.dart';
import '../../features/explore/explore_screen.dart';
import '../../features/favorites/favorites_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/widgets_demo_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/orders/order_detail_screen.dart';
import '../../features/orders/order_review_screen.dart';
import '../../features/orders/orders_screen.dart';
import '../../features/product/product_detail_screen.dart';
import '../../features/product/store_screen.dart';
import '../../features/profile/address_form_screen.dart';
import '../../features/profile/address_list_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/profile/help_screen.dart';
import '../../features/profile/info_page_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/profile/vouchers_screen.dart';
import '../../features/seller/open_store_delivery_screen.dart';
import '../../features/seller/open_store_screen.dart';
import '../../features/seller/product_details_screen.dart';
import '../../features/seller/product_form_screen.dart';
import '../../features/seller/seller_controller.dart';
import '../../features/seller/seller_dashboard_screen.dart';
import '../../features/seller/seller_products_screen.dart';
import '../../features/seller/seller_profile_screen.dart';
import '../../features/seller/seller_shell.dart';
import '../../features/shell/main_shell.dart';
import '../../features/seller/seller_order_detail_screen.dart';
import '../../features/seller/seller_orders_screen.dart';
import '../../features/seller/seller_settings_screen.dart';
import '../../features/seller/wallet_screen.dart';
import '../../features/seller/withdraw_screen.dart';
import '../../features/seller/seller_chat_list_screen.dart';
import '../../features/seller/seller_chat_room_screen.dart';
import '../../shared/widgets/skeleton.dart';
import '../../shared/widgets/skeleton_screens.dart';

/// Daftar alamat layar. Layar baru tinggal ditambah di sini.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const otp = '/otp';
  static const forgotPassword = '/forgot-password';

  // 5 tab utama (pembeli)
  static const home = '/home';
  static const explore = '/explore';
  static const chat = '/chat';
  static const orders = '/orders';
  static const profile = '/profile';

  // Layar penuh (tanpa bottom nav)
  static const cart = '/cart';
  static const productPath = '/product/:id';
  static String product(String id) => '/product/$id';
  static const storePath = '/store/:id';
  static String store(String id) => '/store/$id';

  // Checkout
  static const checkout = '/checkout';
  static const checkoutPayment = '/checkout/payment';
  static const checkoutQris = '/checkout/qris';
  static const checkoutBank = '/checkout/bank';
  static const checkoutEwallet = '/checkout/ewallet';
  static const checkoutConfirm = '/checkout/confirm';
  static const checkoutSuccess = '/checkout/success';

  // Pesanan, favorit, chat, notifikasi
  static const orderDetailPath = '/order/:number';
  static String orderDetail(String number) => '/order/$number';
  static const orderReviewPath = '/order/:number/review';
  static String orderReview(String number) => '/order/$number/review';
  static const favorites = '/favorites';
  static const notifications = '/notifications';
  static const chatRoomPath = '/chat/:storeId';
  static String chatRoom(String storeId) => '/chat/$storeId';

  // Profil dan turunannya
  static const editProfile = '/edit-profile';
  static const addresses = '/addresses';
  static const addressForm = '/addresses/form';
  static const settings = '/settings';
  static const help = '/help';
  static const vouchers = '/vouchers';
  static const infoPath = '/info/:kind';
  static String info(String kind) => '/info/$kind';

  // Mode Penjual
  static const openStore = '/seller/open-store';
  static const openStoreDelivery = '/seller/open-store/delivery';
  static const sellerDashboard = '/seller/dashboard';
  static const sellerProducts = '/seller/products';
  static const sellerOrders = '/seller/orders';
  static const sellerChat = '/seller/chat';
  static const sellerProfile = '/seller/profile';
  static const sellerProductForm = '/seller/product-form';
  static const sellerProductDetails = '/seller/product-form/details';
  static const sellerOrderDetailPath = '/seller/order/:number';
  static String sellerOrderDetail(String number) => '/seller/order/$number';
  static const sellerWallet = '/seller/wallet';
  static const sellerWithdraw = '/seller/wallet/withdraw';
  static const sellerSettings = '/seller/settings';
  static const sellerChatRoomPath = '/seller/chat/:id';
  static String sellerChatRoom(String id) => '/seller/chat/$id';

  static const demo = '/demo'; // layar uji widget dari tahap 2
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  // Layar penjual hanya bisa dibuka kalau toko sudah aktif.
  redirect: (context, state) {
    final path = state.matchedLocation;
    final inSetup = path.startsWith(AppRoutes.openStore);
    final inSeller = path.startsWith('/seller');
    if (inSetup && sellerController.hasStore) {
      return AppRoutes.sellerDashboard;
    }
    if (inSeller && !inSetup && !sellerController.hasStore) {
      return AppRoutes.openStore;
    }
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.register,
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: AppRoutes.otp,
      builder: (context, state) =>
          OtpScreen(phone: (state.extra as String?) ?? ''),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: AppRoutes.cart,
      builder: (context, state) => const CartScreen(),
    ),
    GoRoute(
      path: AppRoutes.productPath,
      builder: (context, state) =>
          ProductDetailScreen(productId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: AppRoutes.storePath,
      builder: (context, state) =>
          StoreScreen(storeId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: AppRoutes.checkout,
      builder: (context, state) => const CheckoutScreen(),
    ),
    GoRoute(
      path: AppRoutes.checkoutPayment,
      builder: (context, state) => const PaymentMethodScreen(),
    ),
    GoRoute(
      path: AppRoutes.checkoutQris,
      builder: (context, state) => const QrisScreen(),
    ),
    GoRoute(
      path: AppRoutes.checkoutBank,
      builder: (context, state) => const BankTransferScreen(),
    ),
    GoRoute(
      path: AppRoutes.checkoutEwallet,
      builder: (context, state) => const EwalletScreen(),
    ),
    GoRoute(
      path: AppRoutes.checkoutConfirm,
      builder: (context, state) => const ConfirmOrderScreen(),
    ),
    GoRoute(
      path: AppRoutes.checkoutSuccess,
      builder: (context, state) => const OrderSuccessScreen(),
    ),
    GoRoute(
      path: AppRoutes.orderDetailPath,
      builder: (context, state) =>
          OrderDetailScreen(number: state.pathParameters['number'] ?? ''),
    ),
    GoRoute(
      path: AppRoutes.orderReviewPath,
      builder: (context, state) =>
          OrderReviewScreen(number: state.pathParameters['number'] ?? ''),
    ),
    GoRoute(
      path: AppRoutes.favorites,
      builder: (context, state) => const FavoritesScreen(),
    ),
    GoRoute(
      path: AppRoutes.notifications,
      builder: (context, state) => const NotificationsScreen(),
    ),
    GoRoute(
      path: AppRoutes.chatRoomPath,
      builder: (context, state) => ChatRoomScreen(
        storeId: state.pathParameters['storeId'] ?? '',
        args: state.extra as ChatArgs?,
      ),
    ),
    GoRoute(
      path: AppRoutes.editProfile,
      builder: (context, state) => const EditProfileScreen(),
    ),
    GoRoute(
      path: AppRoutes.addresses,
      builder: (context, state) =>
          AddressListScreen(pickMode: state.extra == true),
    ),
    GoRoute(
      path: AppRoutes.addressForm,
      builder: (context, state) =>
          AddressFormScreen(address: state.extra as Address?),
    ),
    GoRoute(
      path: AppRoutes.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.help,
      builder: (context, state) => const HelpScreen(),
    ),
    GoRoute(
      path: AppRoutes.vouchers,
      builder: (context, state) => const VouchersScreen(),
    ),
    GoRoute(
      path: AppRoutes.infoPath,
      builder: (context, state) =>
          InfoPageScreen(kind: state.pathParameters['kind'] ?? 'about'),
    ),

    // Mode Penjual: layar penuh
    GoRoute(
      path: AppRoutes.openStore,
      builder: (context, state) => const OpenStoreScreen(),
    ),
    GoRoute(
      path: AppRoutes.openStoreDelivery,
      builder: (context, state) => const OpenStoreDeliveryScreen(),
    ),
    GoRoute(
      path: AppRoutes.sellerProductForm,
      builder: (context, state) => const ProductFormScreen(),
    ),
    GoRoute(
      path: AppRoutes.sellerProductDetails,
      builder: (context, state) => const ProductDetailsScreen(),
    ),
    GoRoute(
      path: AppRoutes.sellerOrderDetailPath,
      builder: (context, state) =>
          SellerOrderDetailScreen(number: state.pathParameters['number'] ?? ''),
    ),
    GoRoute(
      path: AppRoutes.sellerWallet,
      builder: (context, state) => const WalletScreen(),
    ),
    GoRoute(
      path: AppRoutes.sellerWithdraw,
      builder: (context, state) => const WithdrawScreen(),
    ),
    GoRoute(
      path: AppRoutes.sellerSettings,
      builder: (context, state) => const SellerSettingsScreen(),
    ),
    GoRoute(
      path: AppRoutes.sellerChatRoomPath,
      builder: (context, state) => SellerChatRoomScreen(
        chatId: state.pathParameters['id'] ?? '',
        orderNumber: state.extra as String?,
      ),
    ),

    GoRoute(
      path: AppRoutes.demo,
      builder: (context, state) => const WidgetsDemoScreen(),
    ),

    // 5 tab utama pembeli
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const SkeletonGate(
                skeleton: HomeSkeleton(),
                child: HomeScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.explore,
              builder: (context, state) => const SkeletonGate(
                skeleton: ExploreSkeleton(),
                child: ExploreScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.chat,
              builder: (context, state) => const ChatListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.orders,
              builder: (context, state) => const SkeletonGate(
                skeleton: ListSkeleton(),
                child: OrdersScreen(),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // 5 tab utama penjual
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          SellerShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.sellerDashboard,
              builder: (context, state) => const SellerDashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.sellerProducts,
              builder: (context, state) => const SellerProductsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.sellerOrders,
              builder: (context, state) => const SellerOrdersScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.sellerChat,
              builder: (context, state) => const SellerChatListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.sellerProfile,
              builder: (context, state) => const SellerProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
