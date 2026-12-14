import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class ChoiceOption {
  const ChoiceOption(this.value, {this.note, this.enabled = true});

  final String value;
  final String? note; // contoh: "Segera hadir"
  final bool enabled;
}

/// Panel pilihan dari bawah. Mengembalikan pilihan, atau null kalau ditutup.
Future<String?> showChoiceSheet(
  BuildContext context, {
  required String title,
  required List<ChoiceOption> options,
  required String selected,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.75,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(title, style: AppTextStyles.h2),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final o in options)
                      Opacity(
                        opacity: o.enabled ? 1 : 0.45,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: o.enabled
                              ? () => Navigator.pop(ctx, o.value)
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(o.value, style: AppTextStyles.title),
                                      if (o.note != null)
                                        Text(
                                          o.note!,
                                          style: AppTextStyles.caption,
                                        ),
                                    ],
                                  ),
                                ),
                                if (o.value == selected)
                                  const Icon(
                                    AppIcons.check,
                                    size: 22,
                                    color: AppColors.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
