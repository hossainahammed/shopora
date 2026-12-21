import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/theme_controller.dart';

/// AppBar button that smoothly animates between Sun and Moon icons on theme toggle.
class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() {
      final isDark = themeController.isDarkMode;
      return IconButton(
        tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
        onPressed: themeController.toggleTheme,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          transitionBuilder: (child, animation) => RotationTransition(
            turns: Tween<double>(begin: 0.75, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            ),
            child: ScaleTransition(scale: animation, child: child),
          ),
          child: Icon(
            isDark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
            key: ValueKey<bool>(isDark),
            size: 23,
          ),
        ),
      );
    });
  }
}
