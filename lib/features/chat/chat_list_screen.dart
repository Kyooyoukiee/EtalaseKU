import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../data/dummy/dummy_stores.dart';
import '../../shared/widgets/app_tabs.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/search_field.dart';
import '../../shared/widgets/store_avatar.dart';
import 'chat_controller.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final _search = TextEditingController();
  int _tab = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: chatController,
        builder: (context, child) {
          final all = chatController.conversations;
          final unreadCount = all.where((c) => c.unread > 0).length;
          final q = _search.text.trim().toLowerCase();

          final shown = all.where((c) {
            if (_tab == 1 && c.unread == 0) return false;
            if (q.isEmpty) return true;
            final store = storeById(c.storeId);
            return (store?.name.toLowerCase().contains(q) ?? false) ||
                c.messages.last.text.toLowerCase().contains(q);
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    Expanded(child: Text('Pesan', style: AppTextStyles.h1)),
                    IconAction(
                      icon: AppIcons.compose,
                      onTap: () => showMessage(
                        context,
                        'Untuk chat baru, buka halaman toko lalu ketuk Chat Penjual',
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: SearchField(
                  controller: _search,
                  hint: 'Nama toko atau pesan',
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: AppTabs(
                  labels: ['Semua', 'Belum dibaca ($unreadCount)'],
                  selected: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? SingleChildScrollView(
                        child: EmptyState(
                          illustration: 'assets/illustrations/empty_search.svg',
                          title: _tab == 1 && q.isEmpty
                              ? 'Semua pesan sudah dibaca'
                              : 'Belum ada percakapan',
                          message: q.isEmpty
                              ? 'Chat dengan penjual akan muncul di sini.'
                              : 'Tidak ada percakapan yang cocok dengan “${_search.text.trim()}”.',
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                        itemCount: shown.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1),
                        itemBuilder: (context, i) =>
                            _ChatTile(conversation: shown[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    final store = storeById(c.storeId);
    if (store == null) return const SizedBox.shrink();
    final last = c.messages.last;
    final unread = c.unread > 0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () =>
          context.push(AppRoutes.chatRoom(c.storeId), extra: const ChatArgs()),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            StoreAvatar(store: store, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          store.name,
                          style: AppTextStyles.title.copyWith(fontSize: 16),
                        ),
                      ),
                      Text(
                        formatChatTime(last.time),
                        style: AppTextStyles.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          last.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body.copyWith(
                            color: unread
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                            fontWeight: unread
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (unread) ...[
                        const SizedBox(width: 8),
                        Container(
                          constraints: const BoxConstraints(minWidth: 22),
                          height: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Center(
                            child: Text(
                              '${c.unread}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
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
