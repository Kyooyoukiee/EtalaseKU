import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';

import 'core/network/connectivity_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/offline_overlay.dart';

/// Supaya daftar dan slide bisa digeser pakai mouse (berguna saat menguji di Linux).
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}

class EtalaseKuApp extends StatelessWidget {
  const EtalaseKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'EtalaseKU',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
      scrollBehavior: const AppScrollBehavior(),
      // Di layar lebar (misal jendela Linux), tampilan dibatasi selebar HP
      // supaya mirip prototype.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFEDEDED),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: ListenableBuilder(
              listenable: connectivityController,
              builder: (context, ignored) => Stack(
                fit: StackFit.expand,
                children: [
                  child ?? const SizedBox.shrink(),
                  if (connectivityController.isOffline) const OfflineOverlay(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
