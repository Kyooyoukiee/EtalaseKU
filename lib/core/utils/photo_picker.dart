import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../shared/widgets/choice_sheet.dart';
import 'ui.dart';

/// Memilih satu foto dari kamera atau galeri.
/// Mengembalikan path file, atau null kalau dibatalkan.
Future<String?> pickPhoto(BuildContext context) async {
  var source = ImageSource.gallery;

  if (Platform.isAndroid || Platform.isIOS) {
    final choice = await showChoiceSheet(
      context,
      title: 'Pilih foto',
      selected: '',
      options: const [ChoiceOption('Kamera'), ChoiceOption('Galeri')],
    );
    if (choice == null) return null;
    source = choice == 'Kamera' ? ImageSource.camera : ImageSource.gallery;
  }

  try {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    return file?.path;
  } catch (_) {
    if (context.mounted) {
      showMessage(context, 'Foto tidak bisa dibuka. Coba lagi ya.');
    }
    return null;
  }
}
