import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shopora/app/bindings/initial_binding.dart';
import 'package:shopora/app/routes/app_pages.dart';
import 'package:shopora/app/routes/app_routes.dart';
import 'package:shopora/app/theme/app_theme.dart';
import 'package:shopora/app/theme/theme_controller.dart';

class ShoporaApp extends StatelessWidget {
  const ShoporaApp({
    super.key,
    this.initialRoute = AppRoutes.splash,
  });

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final themeController = Get.isRegistered<ThemeController>()
        ? Get.find<ThemeController>()
        : Get.put<ThemeController>(ThemeController(), permanent: true);

    return Obx(
      () => GetMaterialApp(
        title: 'Shopora',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeController.themeMode.value,
        defaultTransition: Transition.cupertino,
        transitionDuration: const Duration(milliseconds: 280),
        initialBinding: InitialBinding(),
        initialRoute: initialRoute,
        getPages: AppPages.pages,
      ),
    );
  }
}
