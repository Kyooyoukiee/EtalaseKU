import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../data/models/order.dart';
import '../../shared/widgets/app_back_button.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/screen_header.dart';
import '../orders/order_controller.dart';
import 'chat_controller.dart';

class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key, required this.storeId, this.args});

  final String storeId;
  final ChatArgs? args;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    chatController.open(widget.storeId);
    chatController.markRead(widget.storeId);
    chatController.addListener(_onChat);
    _scrollToEnd(animate: false);
  }

  @override
  void dispose() {
    chatController.removeListener(_onChat);
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Ada pesan baru: tandai terbaca dan gulir ke bawah.
  void _onChat() {
    chatController.markRead(widget.storeId);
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
    chatController.send(widget.storeId, t);
    if (text == null) _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final store = storeById(widget.storeId);

    if (store == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Pesan', fallbackRoute: AppRoutes.chat),
              const Expanded(
                child: EmptyState(
                  illustration: 'assets/illustrations/empty_search.svg',
                  title: 'Toko tidak ditemukan',
                  message: 'Percakapan ini tidak bisa dibuka.',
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
                  const AppBackButton(fallbackRoute: AppRoutes.chat),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name,
                          style: AppTextStyles.h3.copyWith(fontSize: 20),
                        ),
                        Text(
                          'Aktif 5 menit lalu · biasanya membalas cepat',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.success,
                            fontSize: 12,
                          ),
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
                listenable: chatController,
                builder: (context, child) {
                  final messages = chatController.open(widget.storeId).messages;
                  final order = widget.args?.orderNumber == null
                      ? null
                      : orderController.byNumber(widget.args!.orderNumber!);

                  final children = <Widget>[];

                  if (widget.args?.product != null) {
                    children.add(
                      _ProductContext(
                        args: widget.args!,
                        onShare: () => _send(
                          'Halo Kak, saya mau tanya soal ${widget.args!.product!.name}.',
                        ),
                      ),
                    );
                  }

                  DateTime? prev;
                  for (final m in messages) {
                    if (prev == null || !isSameDay(prev, m.time)) {
                      children.add(
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: Text(
                              formatDayLabel(m.time),
                              style: AppTextStyles.caption,
                            ),
                          ),
                        ),
                      );
                    }
                    children.add(_Bubble(message: m));
                    prev = m.time;
                  }

                  if (order != null) {
                    final cancelled = order.status == OrderStatus.cancelled;
                    children.add(
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: cancelled
                                ? AppColors.errorSoft
                                : AppColors.successSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '#${order.number} · ${order.status.label}',
                            style: AppTextStyles.caption.copyWith(
                              color: cancelled
                                  ? AppColors.error
                                  : AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    children: children,
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 16, 12),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  IconAction(
                    icon: AppIcons.plus,
                    onTap: () =>
                        showMessage(context, 'Lampiran belum tersedia'),
                  ),
                  IconAction(
                    icon: AppIcons.image,
                    onTap: () =>
                        showMessage(context, 'Kirim foto belum tersedia'),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      style: AppTextStyles.body,
                      decoration: const InputDecoration(
                        hintText: 'Tulis pesan...',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        AppIcons.send,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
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

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final me = m.fromMe;

    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        constraints: const BoxConstraints(maxWidth: 290),
        decoration: BoxDecoration(
          color: me ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(me ? 18 : 4),
            bottomRight: Radius.circular(me ? 4 : 18),
          ),
          border: Border.all(
            color: me ? AppColors.primaryTint : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(m.text, style: AppTextStyles.body),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatTime(m.time),
                  style: AppTextStyles.caption.copyWith(fontSize: 11),
                ),
                if (me) ...[
                  const SizedBox(width: 4),
                  Icon(
                    m.read ? AppIcons.checkCheck : AppIcons.check,
                    size: 14,
                    color: m.read ? AppColors.primary : AppColors.textHint,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductContext extends StatelessWidget {
  const _ProductContext({required this.args, required this.onShare});

  final ChatArgs args;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final p = args.product!;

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
              Container(
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: p.imageBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SvgPicture.asset(p.image, fit: BoxFit.contain),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: AppTextStyles.title.copyWith(fontSize: 15),
                    ),
                    if (args.variant != null)
                      Text(args.variant!, style: AppTextStyles.caption),
                    Text(
                      formatRupiah(p.price),
                      style: AppTextStyles.price.copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
              if (args.quantity != null)
                Text(
                  '${args.quantity} ×',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onShare,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                'Bagikan produk ke percakapan ↗',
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
