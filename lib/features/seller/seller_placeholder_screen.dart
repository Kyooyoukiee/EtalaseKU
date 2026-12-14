import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/empty_state.dart';

class SellerPlaceholderScreen extends StatelessWidget {
  const SellerPlaceholderScreen({
    super.key,
    required this.title,
    required this.note,
  });

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MODE PENJUAL',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(title, style: AppTextStyles.h1),
              ],
            ),
          ),
          Expanded(
            child: EmptyState(
              illustration: 'assets/illustrations/empty_orders.svg',
              title: 'Segera hadir',
              message: note,
            ),
          ),
        ],
      ),
    );
  }
}
