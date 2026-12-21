import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:shopora/core/storage/local_storage_service.dart';

class ThemeController extends GetxController {
  ThemeController({LocalStorageService? storage}) : _storage = storage {
    final savedDark = _storage?.getBool(LocalStorageService.themeModeKey);
    if (savedDark != null) {
      themeMode.value = savedDark ? ThemeMode.dark : ThemeMode.light;
    }
  }

  LocalStorageService? _storage;

  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  bool get isDarkMode => themeMode.value == ThemeMode.dark;

  @override
  void onInit() {
    super.onInit();
    if (_storage == null) {
      _hydrateStorage();
    }
  }

  Future<void> _hydrateStorage() async {
    try {
      final storage = await LocalStorageService.init();
      _storage = storage;
      final savedDark = storage.getBool(LocalStorageService.themeModeKey);
      if (savedDark != null) {
        final restored = savedDark ? ThemeMode.dark : ThemeMode.light;
        themeMode.value = restored;
        Get.changeThemeMode(restored);
      }
    } catch (_) {
    }
  }

  Future<void> setDarkMode(bool enabled) async {
    final target = enabled ? ThemeMode.dark : ThemeMode.light;
    themeMode.value = target;
    Get.changeThemeMode(target);
    try {
      final storage = _storage ?? await LocalStorageService.init();
      _storage = storage;
      await storage.setBool(LocalStorageService.themeModeKey, enabled);
    } catch (_) {
    }
  }

  Future<void> toggleTheme() => setDarkMode(!isDarkMode);
}
