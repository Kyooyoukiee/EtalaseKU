import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_back_button.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/order_line_tile.dart';
import '../../shared/widgets/screen_header.dart';
import '../../shared/widgets/status_badge.dart';
import '../chat/widgets/chat_parts.dart';
import 'seller_chat_controller.dart';
import 'seller_order_actions.dart';
import 'seller_orders_controller.dart';

class SellerChatRoomScreen extends StatefulWidget {
  const SellerChatRoomScreen({
    super.key,
    required this.chatId,
    this.orderNumber,
  });

  final String chatId;

  /// Kalau dibuka dari detail pesanan, kartu pesanan tampil di atas chat.
  final String? orderNumber;

  @override
  State<SellerChatRoomScreen> createState() => _SellerChatRoomScreenState();
}

class _SellerChatRoomScreenState extends State<SellerChatRoomScreen> {
  static const _quickReplies = [
    'Pesanan sudah siap diambil',
    'Terima kasih sudah memesan 🙏',
    'Stok tersedia, Kak',
  ];

  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      sellerChats.markRead(widget.chatId);
    });
    sellerChats.addListener(_onChat);
    _scrollToEnd(animate: false);
  }

  @override
  void dispose() {
    sellerChats.removeListener(_onChat);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onChat() {
    sellerChats.markRead(widget.chatId);
    _scrollToEnd();
  }

  void _scrollToEnd({bool animate = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final max = _scroll.position.maxScrollExtent;
      if (animate) {
        _scroll.animateTo(
          max,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(max);
      }
    });
  }

  void _send([String? text]) {
    final t = (text ?? _input.text).trim();
    if (t.isEmpty) return;
    sellerChats.send(widget.chatId, t);
    if (text == null) _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final chat = sellerChats.byId(widget.chatId);

    if (chat == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(
                title: 'Pesan',
                eyebrow: 'MODE PENJUAL',
                fallbackRoute: AppRoutes.sellerChat,
              ),
              Expanded(
                child: EmptyState(
                  illustration: 'assets/illustrations/empty_search.svg',
                  title: 'Percakapan tidak ditemukan',
                  message: 'Percakapan ini tidak bisa dibuka.',
                  actionLabel: 'Ke Pesan',
                  onAction: () => context.go(AppRoutes.sellerChat),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(
                children: [
                  const AppBackButton(fallbackRoute: AppRoutes.sellerChat),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chat.buyerName,
                          style: AppTextStyles.h3.copyWith(fontSize: 20),
                        ),
                        Text(
                          '${chat.buyerPhone} · Pembeli',
                          style: AppTextStyles.caption.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconAction(
                    icon: AppIcons.more,
                    onTap: () =>
                        showMessage(context, 'Menu chat belum tersedia'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([sellerChats, sellerOrders]),
                builder: (context, child) {
                  final order = widget.orderNumber == null
                      ? null
                      : sellerOrders.byNumber(widget.orderNumber!);

                  final children = <Widget>[
                    if (order != null) _OrderCard(orderNumber: order.number),
                    ...chatItems(chat.messages),
                    if (chat.messages.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Text(
                          'Belum ada pesan. Sapa ${chat.buyerName} duluan ya.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                  ];

                  return ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    children: children,
                  );
                },
              ),
            ),
            ChatComposer(
              controller: _input,
              onSend: _send,
              quickReplies: _quickReplies,
              onQuickReply: _send,
              onAttach: () => showMessage(context, 'Lampiran belum tersedia'),
              onImage: () => showMessage(context, 'Kirim foto belum tersedia'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.orderNumber});

  final String orderNumber;

  @override
  Widget build(BuildContext context) {
    final o = sellerOrders.byNumber(orderNumber);
    if (o == null) return const SizedBox.shrink();
    final badge = orderBadge(o);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Pesanan #${o.number}',
                  style: AppTextStyles.caption,
                ),
              ),
              StatusBadge(badge.label, tone: badge.tone),
            ],
          ),
          const SizedBox(height: 10),
          OrderLineTile(line: o.lines.first),
          const SizedBox(height: 4),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push(AppRoutes.sellerOrderDetail(o.number)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(
                'Lihat pesanan ↗',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primaryDark,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
