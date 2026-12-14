import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Saklar on/off bergaya EtalaseKU.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: onChanged,
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.primary
            : const Color(0xFFE5E7EB),
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    );
  }
}
