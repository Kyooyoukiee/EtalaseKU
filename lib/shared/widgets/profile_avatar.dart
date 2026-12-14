import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/profile/profile_controller.dart';

/// Lingkaran foto profil. Kalau belum ada foto, tampil inisial nama.
/// [path] dipakai untuk pratinjau sebelum foto disimpan.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.size = 76, this.path});

  final double size;
  final String? path;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: profileController,
      builder: (context, child) {
        final shown = path ?? profileController.photoPath;
        final file = (shown != null && File(shown).existsSync())
            ? File(shown)
            : null;

        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            shape: BoxShape.circle,
            image: file == null
                ? null
                : DecorationImage(image: FileImage(file), fit: BoxFit.cover),
          ),
          child: file != null
              ? null
              : Center(
                  child: Text(
                    profileController.initials,
                    style: AppTextStyles.h1.copyWith(
                      fontSize: size * 0.37,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
        );
      },
    );
  }
}
