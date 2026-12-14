import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class TimelineStep {
  const TimelineStep(this.title, this.subtitle, {required this.done});

  final String title;
  final String subtitle;
  final bool done;
}

/// Garis waktu status. Urutan: yang terbaru di atas.
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.steps});

  final List<TimelineStep> steps;

  Widget _dot({required bool done, required bool current}) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: current
            ? AppColors.success
            : done
            ? AppColors.primaryTint
            : AppColors.surface,
        border: done ? null : Border.all(color: AppColors.border, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = steps.indexWhere((s) => s.done);

    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 20,
                  child: Column(
                    children: [
                      const SizedBox(height: 3),
                      _dot(done: steps[i].done, current: i == current),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: AppColors.border,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: i < steps.length - 1 ? 18 : 0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          steps[i].title,
                          style: AppTextStyles.title.copyWith(
                            fontSize: 15,
                            color: steps[i].done
                                ? AppColors.textPrimary
                                : AppColors.textHint,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          steps[i].subtitle,
                          style: AppTextStyles.caption.copyWith(
                            fontSize: 13,
                            color: steps[i].done
                                ? AppColors.textSecondary
                                : AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
