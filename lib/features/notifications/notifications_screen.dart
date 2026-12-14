import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_icons.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui.dart';
import '../../shared/widgets/app_tabs.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/icon_action.dart';
import '../../shared/widgets/screen_header.dart';
import 'notification_controller.dart';
import '../chat/chat_controller.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _tabs = ['Semua', 'Pesanan', 'Promo'];
  int _tab = 0;

  bool _inTab(AppNotification n) => switch (_tab) {
    1 => n.type == NotificationType.order || n.type == NotificationType.payment,
    2 => n.type == NotificationType.promo,
    _ => true,
  };

  IconData _icon(NotificationType t) => switch (t) {
    NotificationType.order => AppIcons.clipboardCheck,
    NotificationType.payment => AppIcons.checkCircle,
    NotificationType.chat => AppIcons.chat,
    NotificationType.promo => AppIcons.voucher,
  };

  String? _category(NotificationType t) => switch (t) {
    NotificationType.order => 'Pesanan',
    NotificationType.payment => 'Pembayaran',
    NotificationType.chat => 'Chat',
    NotificationType.promo => null,
  };

  String _dayLabel(DateTime t) {
    final now = DateTime.now();
    if (isSameDay(t, now)) return 'Hari ini';
    if (isSameDay(t, now.subtract(const Duration(days: 1)))) return 'Kemarin';
    return formatDateLong(t);
  }

  Future<void> _open(AppNotification n) async {
    notificationController.markRead(n);
    switch (n.type) {
      case NotificationType.order:
      case NotificationType.payment:
        final number = n.orderNumber;
        if (number != null) {
          context.push(AppRoutes.orderDetail(number));
        }
      case NotificationType.chat:
        final id = n.storeId;
        if (id != null) {
          context.push(AppRoutes.chatRoom(id), extra: const ChatArgs());
        }
      case NotificationType.promo:
        await Clipboard.setData(const ClipboardData(text: 'LOKAL10'));
        if (!mounted) return;
        showMessage(context, 'Kode LOKAL10 disalin');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: notificationController,
          builder: (context, child) {
            final shown = notificationController.items.where(_inTab).toList();

            return Column(
              children: [
                ScreenHeader(
                  title: 'Notifikasi',
                  trailing: IconAction(
                    icon: AppIcons.checkCheck,
                    onTap: () {
                      notificationController.markAllRead();
                      showMessage(context, 'Semua notifikasi ditandai terbaca');
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                  child: AppTabs(
                    labels: _tabs,
                    selected: _tab,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                ),
                Expanded(
                  child: shown.isEmpty
                      ? const EmptyState(
                          illustration: 'assets/illustrations/empty_orders.svg',
                          title: 'Belum ada notifikasi',
                          message:
                              'Kabar pesanan dan promo akan muncul di sini.',
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                          children: _buildList(shown),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildList(List<AppNotification> shown) {
    final widgets = <Widget>[];
    String? lastLabel;

    for (final n in shown) {
      final label = _dayLabel(n.time);
      if (label != lastLabel) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 10),
            child: Text(label, style: AppTextStyles.title),
          ),
        );
        lastLabel = label;
      }

      final category = _category(n.type);
      widgets.add(
        GestureDetector(
          onTap: () => _open(n),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: n.read ? AppColors.surface : AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: n.read ? AppColors.border : AppColors.primaryTint,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(_icon(n.type), size: 26, color: AppColors.primary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.title,
                        style: AppTextStyles.title.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        n.body,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (category != null)
                            Text(
                              category,
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                          const Spacer(),
                          Text(
                            formatTime(n.time),
                            style: AppTextStyles.caption,
                          ),
                        ],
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
    return widgets;
  }
}
