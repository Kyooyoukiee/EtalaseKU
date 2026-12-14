import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/icon_action.dart';
import '../chat_controller.dart';

/// Gelembung chat. Pesan dengan fromMe = true tampil di kanan.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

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

/// Daftar gelembung, dengan penanda tanggal tiap ganti hari.
List<Widget> chatItems(List<ChatMessage> messages) {
  final items = <Widget>[];
  DateTime? prev;

  for (final m in messages) {
    if (prev == null || !isSameDay(prev, m.time)) {
      items.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Text(formatDayLabel(m.time), style: AppTextStyles.caption),
          ),
        ),
      );
    }
    items.add(ChatBubble(message: m));
    prev = m.time;
  }
  return items;
}

/// Kolom ketik di bawah layar chat, dengan baris balasan cepat (opsional).
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.onSend,
    this.onAttach,
    this.onImage,
    this.quickReplies = const [],
    this.onQuickReply,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback? onAttach;
  final VoidCallback? onImage;
  final List<String> quickReplies;
  final ValueChanged<String>? onQuickReply;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (quickReplies.isNotEmpty)
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                itemCount: quickReplies.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, i) => AppChip(
                  label: quickReplies[i],
                  selected: false,
                  onTap: () => onQuickReply?.call(quickReplies[i]),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 16, 12),
            child: Row(
              children: [
                IconAction(icon: AppIcons.plus, onTap: onAttach ?? () {}),
                IconAction(icon: AppIcons.image, onTap: onImage ?? () {}),
                const SizedBox(width: 4),
                Expanded(
                  child: TextField(
                    controller: controller,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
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
                  onTap: onSend,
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
    );
  }
}
