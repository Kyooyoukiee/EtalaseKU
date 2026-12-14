import 'package:material_ui/material_ui.dart';

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

void showComingSoon(BuildContext context, String feature) =>
    showMessage(context, '$feature dibuat di tahap berikutnya');