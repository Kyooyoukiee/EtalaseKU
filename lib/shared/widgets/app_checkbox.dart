import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_icons.dart';
import '../../core/theme/app_colors.dart';

class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: value ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: value ? AppColors.primary : AppColors.textHint,
            width: 1.5,
          ),
        ),
        child: value
            ? const Icon(AppIcons.check, size: 16, color: AppColors.primary)
            : null,
      ),
    );
  }
}