import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';

enum BadgeTone { orange, green, red }

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.label, {super.key, this.tone = BadgeTone.orange});

  final String label;
  final BadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (tone) {
      BadgeTone.orange => (AppColors.primarySoft, AppColors.primaryDark),
      BadgeTone.green => (AppColors.successSoft, AppColors.success),
      BadgeTone.red => (AppColors.errorSoft, AppColors.error),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}